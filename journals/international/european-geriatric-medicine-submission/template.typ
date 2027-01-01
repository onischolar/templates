#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let typ=meta.at("article_type",default:"research")
  let venue="European Geriatric Medicine"
  let lead=3.8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("sciento-table-note").update(0)
    {
      show footnote:f=>{
        counter("sciento-table-note").step()
        context{let mark=numbering("a",counter("sciento-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<sciento-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<sciento-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<sciento-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let declarations()={
    let pairs=(("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"))
    let required(k)=k=="conflicts"
    let key(k)=if named{k}else{k+"-blind"}
    if pairs.any(p=>required(p.at(1)) or present(key(p.at(1)))){
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in pairs{
        if required(k) or present(key(k)){heading(level:2,numbering:none,label);if present(key(k)){s(key(k))}else if k=="conflicts" and meta.at("no_conflict",default:false){[None declared.]};parbreak()}
      }
    }
  }
  let summary-points()={
    let fields=(("Aim","summary-aim"),("Findings","summary-findings"),("Message","summary-message"))
    if (typ in ("research","review") and (present("body") or present("abstract"))) or fields.any(p=>present(p.at(1))){
      heading(numbering:none)[Key summary points]
      for (label,k) in fields{block([#strong(label): #s(k)])}
    }
  }
  let abstract()={
    let fields=("abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if present("abstract") or fields.any(present) or has(meta.at("trial_registration",default:"")){
      heading(numbering:none)[Abstract];s("abstract");parbreak()
      if typ in ("research","review","brief"){for (label,k) in (("Purpose","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions")){block([#strong(label): #s(k)])}}
      else{for k in fields{if present(k){s(k);parbreak()}}}
      if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let title-info()={
    title();identity()
    if named{if present("source-note"){footnote(numbering:n=>"")[#s("source-note")]};section("Acknowledgments","acknowledgements");section("Author note","author-note")}
    else{if present("source-note-blind"){footnote(numbering:n=>"")[#s("source-note-blind")]}}
  }
  if mode=="graphical"{title();heading(numbering:none)[Graphical abstract];set figure(numbering:none);s("graphical-abstract");return}
  if mode=="title"{title-info();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  title-info()
  summary-points()
  abstract()
  if present("graphical-abstract"){if mode=="complete"{heading(numbering:none)[Graphical abstract];{set figure(numbering:none);s("graphical-abstract")};counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}else{block(if typ=="letter"{[The graphical abstract is not accepted in letters; retained in the complete copy.]}else{[The graphical abstract is supplied separately.]})}}
  counter(footnote).update(0)
  let manuscript-body()={
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
      x
    }
    if stop==none{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  },levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));oni-run-in-headings(s("appendix"),levels:(4,5))}}
  }
  if typ=="letter" and mode!="complete"{
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let kind=if f.kind==image{"Figure"}else{"Table"}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:kind,number:n))<egm-omitted-art>])
      block(width:100%,[#kind #n is not accepted in letters; retained in the complete copy.])
    }
    show table:t=>{pdf.artifact([#metadata("table")<egm-omitted-art>]);block(width:100%,[This table is not accepted in letters; retained in the complete copy.])}
    manuscript-body()
  }else{manuscript-body()}
  section("Additional notes","notes")
  if present("body") or present("abstract") or ("funding","conflicts","data-availability","materials-availability","code-availability","author-contributions","ethics","consent").any(k=>present(if named{k}else{k+"-blind"})){declarations()}
  references()
  if typ=="letter" and mode!="complete"{
    if present("figure-legends"){block([Figure captions are retained in the complete copy; letters do not accept figures.])}
    if present("table-legends"){block([Table captions are retained in the complete copy; letters do not accept tables.])}
  }else{section("Additional figure legends","figure-legends");section("Table legends","table-legends")}
  section("Supplementary material captions","supplementary-caption")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
