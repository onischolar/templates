#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let exists(x)=x not in (none,"",[],[ ])
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let names=authors.map(a=>a.name)
  let names-en=authors.map(a=>{
    let n=a.at("name_en",default:"")
    if exists(n){n}else{a.name}
  })
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(a=>a.name).filter(exists).dedup()
  // Nov 2024 official manuscript typography: 5号 Song, small 5号 Kai abstract,
  // single spacing throughout; no publisher folio, volume or issue metadata is invented.
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:78pt,y:72pt),numbering:"· 1 ·",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2.6pt,spacing:2.6pt,justify:true)
  let central(c,face:zh-serif,size:10.5pt,bold:false,after:6pt,sticky:false) = block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:size*.25,spacing:size*.25,justify:false)
    align(center,c)
  })
  let abstract-line(c,en:false) = block(width:100%,above:0pt,below:3pt,{
    set text(font:if en{latin-serif}else{zh-kai},size:9pt)
    set par(first-line-indent:0pt,leading:2.25pt,spacing:2.25pt,justify:true)
    c
  })
  central(meta.title,size:16pt,bold:true,after:8pt,sticky:true)
  if exists(m("subtitle")){
    central([——#m("subtitle")],face:zh-fangsong,size:14pt,after:10pt,sticky:true)
  }
  if names.len()>0{
    central(names.join("，"),face:zh-kai,size:12pt)
  }
  if exists(s("abstract")){
    abstract-line([#strong[摘要：]#s("abstract")])
  }
  if meta.keywords_list.len()>0{
    abstract-line([#strong[关键词：]#meta.keywords_list.join("；")])
  }
  if exists(m("title_en")){
    central(m("title_en"),face:latin-serif,size:16pt,bold:true,after:5pt,sticky:true)
  }
  if exists(m("subtitle_en")){
    central(m("subtitle_en"),face:latin-serif,size:14pt,sticky:true)
  }
  if named and names-en.len()>0 and exists(m("title_en")){
    central(names-en.join(", "),face:latin-serif,size:10.5pt)
  }
  if exists(s("abstract-en")){
    abstract-line([#strong[Abstract: ]#s("abstract-en")],en:true)
  }
  if meta.keywords_en_list.len()>0{
    abstract-line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],en:true)
  }
  // The publication specimen prints author information after the two abstracts.
  // For a blinded manuscript all identifying and funding fields are omitted.
  if named {
    let notes=()
    let bio=m("author_bio")
    let additional-names=names.filter(n=>not str(bio).contains(n))
    if additional-names.len()>0 {notes.push(additional-names.join("，"))}
    let additional-units=units.filter(u=>not str(bio).contains(u))
    if additional-units.len()>0 {notes.push(additional-units.join("；"))}
    if exists(bio){notes.push(bio)}
    if exists(m("contact")) {notes.push(m("contact"))}
    if exists(m("funding")) {notes.push(m("funding"))}
    if notes.len()>0 {abstract-line([#strong[作者简介：]#notes.join("；")])}
  }
  v(8pt)

  // Circled explanatory and indirect citation notes start anew on every page.
  // Indirect citations are entered as footnotes by the author; direct quotes use MLA.
  
  set footnote.entry(separator:line(length:33%,stroke:.45pt),clearance:7pt,indent:0pt,gap:2pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.25pt,spacing:2.25pt,justify:true)

  set heading(numbering:(..nums)=>{
    let a=nums.pos()
    if a.len()==1{numbering("一、",a.last())}
    else if a.len()==2{numbering("（一）",a.last())}
    else if a.len()==3{numbering("1.",a.last())}
    else{numbering("（1）",a.last())}
  })
  // Official level 2 (section level following the title), Chinese 四号 Heiti;
  // subsequent level five-point Song bold. Heading semantics are retained.
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:14pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt,justify:false)
  show heading:set block(sticky:true,above:8pt,below:5pt)
  show quote.where(block:true):it=>block(inset:(x:2em),{
    set text(font:zh-kai,size:10.5pt)
    set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt,justify:true)
    it.body
    if it.attribution!=none{align(right,[— #it.attribution])}
  })
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.8em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.25pt,spacing:2.25pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.25pt,spacing:2.25pt,justify:false)
  show: oni-figures
  set math.equation(numbering:"(1)",number-align:end)

  s("body")
  if exists(s("appendix")) {
    {
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }
  }
  if named and exists(s("acknowledgements")) {
    heading(numbering:none)[致谢]
    s("acknowledgements")
  }
  let manual=m("bibliography_mode")=="manual" and exists(s("bib_manual"))
  let bibliography=if manual {s("bib_manual")}else{s("bibliography")}
  if exists(bibliography){
    block(width:100%,above:8pt,below:4pt,sticky:true,[#strong[引用作品【Works Cited】]])
    // Exact bilingual, pinyin-transcribed references can be supplied by the author
    // using the manuscript bibliography slot, not rebuilt by parsing their text.
    render-bib(bibliography,size:9pt,leading:2.25pt,entry-spacing:2.25pt)
  }
}
