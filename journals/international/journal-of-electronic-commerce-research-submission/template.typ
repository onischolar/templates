#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let final=g("manuscript_stage")=="camera-ready"
  let fs=if final{10pt}else{12pt}
  let lead=if final{1.5pt}else{15.6pt}
  let step=fs+lead
  let odd-header={
    [Journal of Electronic Commerce Research]
    for (label,k) in (("VOL","volume"),("NO","issue"),("","publication_year")){
      if has(g(k)){[, #if has(label){label;[ ]}#g(k)]}
    }
  }
  let even-header={
    if named and has(g("running_authors")){
      g("running_authors")
      if has(g("running_title")){[: ]}
    }
    if has(g("running_title")){g("running_title")}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center,
    header:if final{context align(center,text(size:9pt,if calc.odd(counter(page).get().first()){odd-header}else{even-header}))}else{none})
  set text(font:("Times New Roman",)+latin-serif,lang:meta.lang_code,size:fs,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:if final{.25in}else{(amount:.5in,all:true)},leading:lead,spacing:lead,justify:final)
  set heading(numbering:if final{"1.1."}else{none})
  show heading:set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,justify:false)
  show heading:set block(width:100%,sticky:true,above:if final{0pt}else{step},below:if final{0pt}else{lead})
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set block(above:if final{step}else{step},below:if final{0pt}else{lead})
  show heading.where(level:1):set align(if final{left}else{center})
  show heading.where(level:2):set text(weight:if final{"regular"}else{"bold"})
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set figure(gap:if final{3pt}else{6pt})
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(left)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:fs)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure:set block(above:step,below:step)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:step,below:step)
  show footnote.entry:set text(size:if final{9pt}else{10pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>if final and e.note.body==[Corresponding author]{[\[1\] #e.note.body]}else{e}
  show: oni-figures

  let sec(label,k)=if has(s(k)){
    heading(numbering:none,label)
    s(k)
    parbreak()
  }
  let titleline()=if has(meta.title){
    block(width:100%,sticky:true,below:if final{2*step}else{lead},align(center,text(size:12pt,weight:"bold",meta.title)))
  }
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  let identity()=if named{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    set align(center)
    let designated=authors.position(a=>a.at("corresponding",default:false))
    let first-email=authors.position(a=>has(a.at("email",default:"")))
    let correspondent=if designated!=none{designated}else{first-email}
    for (i,a) in authors.enumerate(){
      block(width:100%,below:step,sticky:true,{
        a.name
        if final and i==correspondent{footnote(numbering:n=>"1")[Corresponding author]}
        for unit in aff(a){linebreak();unit}
        for value in (a.at("address",default:""),a.at("email",default:"")){
          if has(value){linebreak();value}
        }
      })
    }
    sec("Author note","author-note")
    sec("Contact details","contact-details")
  }
  let abstract()={
    if has(s("abstract")){
      block(width:100%,sticky:true,above:if final{step}else{lead},below:step,
        align(center,strong[Abstract]))
      {set par(first-line-indent:0pt);s("abstract")}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:lead,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:lead,hanging-indent:if final{.25in}else{.5in})
    }else{s("bib_manual")}
  }
  let appendix()={
    let ap=s("appendix")
    if not has(ap){return}
    let parts=if ap.has("children"){ap.children}else{(ap,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let label=if count==1{[Appendix]}else{[Appendix #letter]}
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:parts.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{label}else{[ #letter.#n.pos().slice(1).map(str).join(".")]})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:step,below:lead,{
          strong(label)
          if h.body!=[Appendix]{linebreak();strong(h.body)}
        })
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  if final and g("first_page").match(regex("^[1-9][0-9]*$"))!=none{counter(page).update(int(g("first_page")))}
  titleline()
  identity()
  abstract()
  s("body")
  s("tables")
  s("figures")
  if named{
    for (label,k) in (("Acknowledgment","acknowledgements"),("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("AI use declaration","ai-declaration")){sec(label,k)}
  }else{sec("AI use declaration","ai-declaration-blind")}
  refs()
  appendix()
  sec("Data Availability Statement",if named{"data-availability"}else{"data-availability-blind"})
  sec("Supplementary material","supplement")
}
