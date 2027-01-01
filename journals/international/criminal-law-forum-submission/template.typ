#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(x:1cm))
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let lead=8.7pt
  let runhead=meta.at("running_head",default:"")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center,header:if has(runhead){align(center,text(size:10pt,runhead))}else{none})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:(..nums)=>{let n=nums.pos();if n.len()==1{numbering("I.",n.first())}else{numbering("1.1",..n)}})
  show heading:set text(size:12pt,weight:"regular",style:"italic")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:lead+6pt,below:lead,sticky:true,align(center,text(style:"normal",[#if h.numbering!=none{counter(heading).display(h.numbering);[ ]}#upper(h.body)])))
  show heading.where(level:4):set text(size:12pt,style:"italic")
  show heading.where(level:5):h=>emph([#h.body. ])
  show quote.where(block:true):set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt)
  show quote.where(block:true):set block(above:lead,below:lead)
  set footnote(numbering:"1")
  set footnote.entry(gap:4pt,clearance:10pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    p.body
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let title()={
    if has(meta.title){block(width:100%,below:lead,align(center,text(size:14pt,upper(meta.title))))}
  }
  let identity()=if named{
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    for (label,k) in (("Correspondence address","correspondence_address"),("Telephone","correspondence_phone"),("Fax","correspondence_fax")){if has(meta.at(k,default:"")){block([#label: #meta.at(k)])}}
    if present("contact-details"){s("contact-details")}
    if present("source-note"){footnote[#s("source-note")]}
  }else{if present("source-note-blind"){footnote[#s("source-note-blind")]}}
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let private-section(label,k)=section(label,if named{k}else{k+"-blind"})
  let manual()=if present("bib_manual"){heading(numbering:none)[Manually supplied reference list];s("bib_manual")}
  if mode=="manual-references"{manual();return}
  if mode=="title"{title();identity();if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")};return}
  if mode=="supplement"{title();block([Criminal Law Forum]);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");return}
  title();identity()
  if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let methods-tail()={let k=if named{"ai-declaration"}else{"ai-declaration-blind"};if present(k){heading(level:2,numbering:none)[AI use declaration];s(k);parbreak()}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{methods-tail()};x}
    if stop==none{methods-tail()}
  },levels:(5,))
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+6pt,below:lead,sticky:true,align(center,strong([Appendix #counter(heading).display(h.numbering) #h.body])))
    s("appendix")
  }}
  section("Additional notes","notes")
  if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
  let declarations=(("Funding","funding"),("Disclosure of potential conflicts of interest","conflicts"),("Research involving Human Participants and/or Animals","ethics"),("Informed consent","consent"),("Data availability","data-availability"),("Author contributions","author-contributions"))
  if declarations.any(((_,k))=>present(if named{k}else{k+"-blind"})){
    heading(numbering:none)[Compliance with Ethical Standards]
    for (label,k) in declarations{let key=if named{k}else{k+"-blind"};if present(key){heading(level:2,numbering:none,label);s(key);parbreak()}}
  }
  if present("bib_manual"){if mode=="complete"{manual()}else{block([Additional references#footnote(s("bib_manual"))])}}
  section("Additional figure legends","figure-legends");section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
