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
  let target=meta.at("target_journal",default:"eaa")
  let eaa=target=="eaa"
  let jcpb=target=="jcpb"
  let jo=target=="jo"
  let acta=target=="acta"
  let jic=target=="jic"
  let aquatic=target=="aquatic"
  let venue=if eaa{"Experimental and Applied Acarology"}else if jcpb{"Journal of Comparative Physiology B"}else if jo{"Journal of Ornithology"}else if acta{"acta ethologica"}else if jic{"Journal of Insect Conservation"}else if aquatic{"Aquatic Sciences"}else{"European Journal of Wildlife Research"}
  let lead=if jcpb{13pt}else{3.8pt}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:9pt) if (jo or jic) and meta.at("line_numbers",default:true) and mode in ("main","complete")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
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
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))}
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
  let declaration-key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    let pairs=(("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent to publish","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"))
    if present("body") or pairs.any(((_,k))=>present(declaration-key(k))){
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in pairs{
        let key=declaration-key(k)
        let required=k=="conflicts" or (eaa and k=="funding") or (not jo and k=="data-availability" and meta.at("article_type",default:"research") in ("research","methodology","brief","acta-short","jic-short"))
        if required or present(key){heading(level:2,numbering:none,label);s(key);parbreak()}
      }
    }
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if jic and (parts.any(present) or present("body") or present("conservation-implications")){
      heading(numbering:none)[Abstract]
      let research=meta.at("article_type",default:"research")=="research"
      if present("abstract") and (not research or present("abstract-objective")){s("abstract");parbreak()}
      let structured=(("Introduction","abstract-objective"),("Aims/Methods","abstract-methods"),("Results","abstract-results"),("Discussion","abstract-conclusions"))
      for (label,k) in structured{if research or present(k){heading(level:2,numbering:none,label);if k=="abstract-objective" and not present(k){s("abstract")}else{s(k)};parbreak()}}
      if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
      heading(level:2,numbering:none)[Implications for insect conservation];s("conservation-implications");parbreak()
    }else{
      if parts.any(present){heading(numbering:none)[Abstract];for k in parts{if present(k){s(k);parbreak()}}}
      section("Implications for insect conservation","conservation-implications")
    }
    if not jic and has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let title-notes()={
    let k=declaration-key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Author note","author-note");section("Acknowledgments","acknowledgements")}
    if jo{
      let law=declaration-key("experiment-law")
      if present(law){s(law);parbreak()}
    }else{section("Experimental compliance",declaration-key("experiment-law"))}
  }
  let separate= named and (people.len()>0 or ("source-note","author-note","acknowledgements","experiment-law","contact-details").any(present))
  let si(with-title:true)={
    if with-title{title();block(venue);identity()}
    heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    s("supplement")
    section("Supplementary material captions","supplementary-caption")
  }
  if mode=="cover"{title();if named{identity();section("Cover letter","cover-letter")};return}
  if mode=="title"{title();identity();title-notes();abstract();return}
  if mode=="supplement"{si();references();return}
  if separate{title();identity();title-notes();pagebreak(weak:true)}
  title()
  if not separate{identity();title-notes()}
  abstract()
  section("List of symbols","symbols")
  counter(footnote).update(0)
  oni-run-in-headings({
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let di=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Discussion],[DISCUSSION],[Results and Discussion],[Results and discussion]))
    let ds=if di==none{none}else{range(di+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if present(declaration-key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(declaration-key("ai-declaration"));parbreak()}
    let sampling()=if has(meta.at("sampling_note",default:"")){heading(level:2,numbering:none)[Sample assessment];meta.sampling_note;parbreak()}
    let limits()=if has(meta.at("sampling_generalization",default:"")){heading(level:2,numbering:none)[Sampling limitations];meta.sampling_generalization;parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai();sampling()};if ds!=none and i==ds{limits()};x}
    if stop==none{ai();sampling()}
    if ds==none{limits()}
  },levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set math.equation(numbering:n=>[(#letter#n)])
        if starts.len()==0{heading(level:1,[Appendix])}
        oni-run-in-headings(pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join(),levels:(4,5))
      }
    }
  }
  section("Additional notes","notes")
  if eaa{references()}
  declarations()
  if not eaa{references()}
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if present("supplement"){
    if mode=="complete"{pagebreak(weak:true);si()}else{section("Supplementary material captions","supplementary-caption");block([Supplementary material is supplied separately.])}
  }else{section("Supplementary material captions","supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block([The cover letter accompanies the submission separately.])}}
}
