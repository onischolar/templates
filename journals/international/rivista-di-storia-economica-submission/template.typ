#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let key(k)=if named{k}else{k+"-blind"}
  let mode=meta.at("document_part",default:"main")
  let lead=if meta.at("spacing",default:"onehalf")=="single"{1.8pt}else{8.7pt}
  let typ=meta.at("article_type",default:"research")
  let venue="Rivista di Storia Economica / Italian Review of Economic History"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,style:"normal",weight:"regular",lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:6pt,first-line-indent:.5in,justify:true)
  show strong:it=>text(weight:"regular",style:"italic",it.body)
  show underline:it=>emph(it.body)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(size:11pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt,weight:"regular")
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let table-notes(body)=context{
    let start=here()
    counter("rse-table-note").update(0)
    {
      show footnote:f=>{
        counter("rse-table-note").step()
        context{let mark=numbering("a",counter("rse-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<rse-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<rse-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,text(size:10pt,[#super(m.value.mark) #m.value.body]))}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<rse-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#p.number #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{table-notes(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let part(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){
    if typ=="note"{block(width:100%,align(center,text(style:"italic")[Research note]))}
    block(width:100%,below:14pt,align(center,text(size:12pt,style:"normal",meta.title)))
  }
  let identity()=if named{
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let detail=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,{
        set par(first-line-indent:0pt,justify:false)
        a.name
        if a in marked or (marked.len()==0 and a==fallback){[ (Corresponding author)]}
        if detail.len()>0{linebreak();detail.join("; ")}
      })
    }
    part("Contact information","contact-details")
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if parts.any(present){heading(numbering:none)[Abstract];for k in parts{if present(k){s(k);parbreak()}}}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
    if has(meta.at("jel_codes",default:"")){block([*JEL classification:* #meta.jel_codes])}
  }
  let cover()={
    title();identity();abstract()
    if named{part("Acknowledgements","acknowledgements");part("Funding","funding");part("Author note","author-note")}else{part("Funding","funding-blind")}
    part("AI use declaration",key("ai-declaration"))
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:6pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  if mode=="cover"{cover();return}
  if mode=="letter"{title();identity();if named{part("Cover letter","cover-letter")};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supporting material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");part("Supplementary material captions","supplementary-caption");refs();return}
  if mode=="complete"{cover();pagebreak(weak:true)}
  title()
  if named and mode=="main" and people.len()>0{block(width:100%,align(center,people.map(a=>a.name).join(", ")))}
  if mode=="main"{
    if ("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(present) or meta.keywords_list.len()>0 or has(meta.at("jel_codes",default:"")){
      block([The abstract, keywords and JEL classification appear on the separate cover sheet.])
    }
    if named and (present("acknowledgements") or present("author-note") or present("funding") or present("contact-details")){block([Author details and acknowledgements appear on the separate cover sheet.])}
    if present(key("ai-declaration")){block([The AI-use declaration accompanies the submission separately.])}
  }
  if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]}
  counter(footnote).update(0)
  oni-run-in-headings(s("body"),levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    s("appendix")
  }}
  part("Additional notes","notes")
  if ("conflicts","author-contributions","ethics","consent","data-availability").any(k=>present(key(k))){
    heading(numbering:none)[Declarations]
    for (label,k) in (("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability")){
      part(label,key(k))
    }
  }
  refs()
  part("Additional figure legends","figure-legends");part("Table legends","table-legends")
  if mode!="complete" or not present("supplement"){part("Supplementary material captions","supplementary-caption")}
  if present("supplement"){if mode=="complete"{
    pagebreak(weak:true);title();block(venue);identity()
    heading(numbering:none)[Supporting material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");part("Supplementary material captions","supplementary-caption")
  }else{block([Supporting material accompanies the submission separately.])}}
  if named and present("cover-letter"){if mode=="complete"{part("Cover letter","cover-letter")}else{block([The cover letter accompanies the submission separately.])}}
}
