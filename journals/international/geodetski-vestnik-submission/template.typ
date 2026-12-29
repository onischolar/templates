#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let blind=meta.is_blind
  let sl=meta.lang_code=="sl"
  let a=if blind{()}else{meta.authors}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let sl-title=if sl{meta.title}else{g("title_sl")}
  let en-title=if sl{g("title_en")}else{meta.title}
  let combined(x,y)=if has(x) and has(y){[#x#parbreak()#y]}else if has(x){x}else{y}
  let sl-abstract=if sl{combined(s("abstract"),s("abstract-sl"))}else{s("abstract-sl")}
  let en-abstract=if sl{s("abstract-en")}else{combined(s("abstract"),s("abstract-en"))}
  let sl-key=if sl{meta.keywords_list.join(", ")}else{g("keywords_sl")}
  let en-key=if sl{meta.keywords_en_list.join(", ")}else{meta.keywords_list.join(", ")}
  let mode=g("document_part",d:"manuscript")
  let degrees=g("author_degrees").split(regex("\\s*;\\s*"))
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:11pt*.725,spacing:11pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set block(above:19pt,below:11pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:if sl{[Slika]}else{[Figure]})
  show figure.where(kind:table):set figure(supplement:if sl{[Preglednica]}else{[Table]})
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:11pt,below:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let titles()={
    for t in (sl-title,en-title){
      if has(t){block(width:100%,sticky:true,align(center,text(size:12pt,weight:"bold",t)))}
    }
  }
  let author-info()={
    for (i,x) in a.enumerate(){
      let deg=degrees.at(i,default:"")
      block(width:100%,sticky:true,[
        #x.name#if has(deg){[, #deg]}
        #for u in x.affiliation_list{linebreak();u.name}
        #if has(x.at("address",default:"")){linebreak();x.address}
        #if has(x.at("email",default:"")){linebreak();x.email}
        #if x.at("corresponding",default:false){linebreak();[Corresponding author]}
      ])
    }
  }
  let section(lbl,k)={if has(s(k)){heading(numbering:none,lbl);s(k)}}
  if mode=="registration"{
    set page(paper:"a4",margin:(top:25mm,bottom:15mm,x:22mm),numbering:none)
    set text(font:("Myriad Pro",)+latin-sans,size:11pt)
    set par(leading:3.55pt,spacing:5pt)
    align(center,strong[REGISTRATION OF THE ARTICLE])
    block(above:18pt,below:11pt,[*Title of reviewed article in Slovenian language:*#linebreak()#sl-title])
    block(above:11pt,below:11pt,[*Title of reviewed article in English language:*#linebreak()#en-title])
    if not blind {
      block(above:11pt,below:11pt,[*Name and family name of the author/s with academic titles, affiliations (postal addresses) and e-mail:*])
      author-info()
      section([Acknowledgements (if relevant)],"acknowledgements")
      section([Funding (if relevant)],"funding")
      if has(s("competing-interests")) or has(s("conflict-of-interest")){
        heading(numbering:none)[Declaration of interest]
        combined(s("competing-interests"),s("conflict-of-interest"))
      }
      block(above:16pt,below:11pt,align(center,strong[DECLARATION OF AUTHORSHIP AND AGREEMENT ON COPYRIGHT]))
      block([□ The authors confirm that the article is an original work, which has not been published yet and has currently not been submitted for publication to any other journal. All authors have agreed to the publication of the submitted version.])
      block([□ If the manuscript is accepted for publication, the authors agree that the manuscript with authors’ names and affiliation will be published as open-access article in Geodetski vestnik according to the CC BY-NC 4.0 licence (more information at https://creativecommons.org/licenses/by-nc/4.0/legalcode).])
      block(width:100%,breakable:false,{
        v(10mm)
        [Place and date: #g("place_date")]
        v(10mm)
        [Corresponding author: #a.filter(x=>x.at("corresponding",default:false)).map(x=>x.name).join(", ")]
        v(10mm)
        line(length:65mm,stroke:.5pt)
      })
      section([Cover letter],"cover-letter")
    }
  }else{
    titles()
    if a.len()>0{block(width:100%,above:7pt,below:11pt,align(center,a.map(x=>x.name).join(", ")))}
    if has(sl-abstract){
      block(above:20pt,below:8pt,strong[IZVLEČEK])
      sl-abstract
    }
    if has(sl-key){block([*KLJUČNE BESEDE:* #sl-key])}
    if has(en-abstract){
      block(above:20pt,below:8pt,strong[ABSTRACT])
      en-abstract
    }
    if has(en-key){block([*KEYWORDS:* #en-key])}
    if has(sl-abstract) or has(en-abstract) or has(sl-key) or has(en-key){pagebreak(weak:true)}
    slots.body
    section(if sl{[Sklep]}else{[Conclusions]},"conclusion")
    s("figures")
    s("tables")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
    section(if sl{[Dodatno gradivo]}else{[Supplementary material]},"supplementary")
    if has(s("bibliography")) or has(s("bib_manual")){
      block(above:15pt,below:8pt,strong(if sl{[Literatura in viri:]}else{[Literature and references:]}))
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:11pt,hanging-indent:0pt)}
      else{s("bib_manual")}
    }
    if not blind {
      author-info()
      section(if sl{[Zahvala]}else{[Acknowledgements]},"acknowledgements")
      section(if sl{[Financiranje]}else{[Funding]},"funding")
      if has(s("competing-interests")) or has(s("conflict-of-interest")){
        heading(numbering:none)[Declaration of interest]
        combined(s("competing-interests"),s("conflict-of-interest"))
      }
      if has(s("cover-letter")){block(text(style:"italic",if sl{[Spremno pismo je v ločenem obrazcu za prijavo članka.]}else{[Your cover letter is included in the separate registration form.]}))}
    }
  }
}
