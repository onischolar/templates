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
  let venue="Materials and Structures"
  let two=meta.at("columns_layout",default:"two")=="two"
  let lead=2pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:if two{(inside:23.6mm,outside:26.4mm,top:26mm,bottom:55mm)}else{(x:25mm,y:25mm)},numbering:"1",number-align:top+right)
  set columns(gutter:8mm)
  set text(font:("New Computer Modern",) + latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:2pt,first-line-indent:(amount:1.5em,all:false),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:7pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:8pt)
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
    let captions={set text(size:8pt);set par(leading:1.5pt,spacing:1.5pt);p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{set text(size:8pt);set par(leading:1.5pt,spacing:1.5pt);body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){
    block(width:100%,below:10pt,align(center,text(size:17pt,weight:"regular",meta.title)))
  }
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,align(center,[#text(size:12pt,a.name)#if details.len()>0{linebreak();text(size:11pt,details.join("; "))}]))
    }
    section("Contact details","contact-details")

  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let typ="research"
  let title-info()={
    title();identity()
    if named{
      if present("source-note"){footnote(numbering:n=>"")[#s("source-note")]}
      section("Acknowledgments","acknowledgements");section("Author note","author-note")
    }else{if present("source-note-blind"){footnote(numbering:n=>"")[#s("source-note-blind")]}}
  }
  let abstract()={
    let pairs=(("Purpose","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions"))
    if present("abstract") or present("abstract-results") or pairs.any(((_,k))=>present(k)){
      heading(numbering:none)[Abstract];s("abstract")
      for (label,k) in pairs{if not (typ in ("case","letter")) or present(k){block([#strong(label): #s(k)])}}

    }
    if meta.keywords_list.len()>0{block(width:100%,text(size:8pt,[*Keywords:* #meta.keywords_list.join(", ")]))}
  }
  let declarations()={
    let pairs=(("Funding","funding"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions"),("Competing interests","conflicts"))
    let ethical=(("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"))
    let key(k)=if named{k}else{k+"-blind"}
    if typ in ("research","review","case","how") or (pairs+ethical).any(((_,k))=>present(key(k))){
      heading(numbering:none)[Statements and Declarations]
      if ethical.any(((_,k))=>present(key(k))){
        heading(level:2,numbering:none)[Compliance with Ethical Standards]
        for (label,k) in ethical{if present(key(k)){heading(level:3,numbering:none,label);s(key(k));parbreak()}}
      }
      for (label,k) in pairs{if present(key(k)) or k=="conflicts" or (typ=="research" and k=="data-availability"){heading(level:2,numbering:none,label);s(key(k));parbreak()}}
    }
  }
  if mode=="title"{title-info();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  title-info()
  if present("abstract") or meta.keywords_list.len()>0 or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(present){
    {set text(size:9pt);set par(leading:2pt,spacing:2pt,first-line-indent:0pt);show heading.where(level:1):set text(size:9pt);show heading.where(level:1):set align(center);show heading.where(level:1):set block(above:8pt,below:3pt);pad(x:24pt,abstract())}
  }
  columns(if two{2}else{1},gutter:8mm,{
  counter(footnote).update(0)
  {
  let render-body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()={let key=if named{"ai-declaration"}else{"ai-declaration-blind"};if present(key){heading(level:2,numbering:none)[AI use declaration];s(key);parbreak()}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:(4,5))
  render-body()
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    oni-run-in-headings(s("appendix"),levels:(4,5))
  }}
  }
  section("Additional notes","notes")
  if present("body") or present("abstract"){declarations()}
  references();section("Additional figure legends","figure-legends");section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption")
  if present("supplement"){if mode=="complete"{section("Supplementary information","supplement")}else{block([Supplementary information is supplied separately.])}}
  })
}
