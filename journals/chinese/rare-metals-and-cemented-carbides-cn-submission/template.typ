#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let present(x) = x not in (none,"",[],[ ])
  let field(k) = meta.at(k,default:"")
  let part(k) = slots.at(k,default:none)
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let institutions = affiliations.map(a=>a.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // Editorial recommended five-point Chinese body and 1.5 line spacing.
  // A4 single-column author manuscript; not a reproduction of production furniture.
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7.6pt,spacing:7.6pt)
  let names(a,en:false) = {
    let english=a.at("name_en",default:"")
    if en and present(english) {
      let words=english.split(" ").filter(v=>v!="")
      if a.name.match(regex("[一-龥]"))!=none and words.len()>0 {
        (upper(words.first()),..words.slice(1)).join(" ")
      } else {english}
    } else {a.name}
    let belong=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in institutions).dedup()
    if institutions.len()>1 and belong.len()>0 {
      super(belong.map(u=>str(institutions.position(n=>n==u)+1)).join(","))
    }
    if a.at("corresponding",default:false) {super([\*])}
  }
  let unit-lines(en:false) = {
    let rows=()
    for (i,org) in institutions.enumerate() {
      let translated=affiliations.find(u=>u.name==org and present(u.at("name_en",default:"")))
      let value=if en {if translated!=none {translated.name_en}else{none}}else{org}
      if present(value) {
        rows.push(if institutions.len()>1 {[#(i+1). #value]}else{value})
      }
    }
    rows.join(linebreak())
  }
  let centered(content,font:zh-serif,size:10.5pt,weight:"regular",after:4pt,sticky:true) = block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    align(center,content)
  })
  let abstract-line(label,body,en:false)=block(width:100%,above:0pt,below:5.25pt,{
    set text(font:if en {latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    text(font:if en {latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  let note-lines=()
  if not meta.is_blind {
    for (key,header) in (
      ("funding","基金项目："),
      ("author_bio","第一作者简介："),
      ("contact_address","通信地址："),
      ("first_author_phone","联系电话："),
      ("first_author_email","电子邮箱："),
      ("advisor_bio","导师简介："),
      ("corresponding_info","通信作者："),
    ) {
      if present(field(key)) {note-lines.push([#header#field(key)])}
    }
  }
  let has-note=note-lines.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - (if has-note {1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  centered(meta.title,font:zh-strong,size:18pt,weight:"bold",after:8pt)
  if authors.len()>0 {
    centered(authors.map(a=>names(a)).join("，"),size:12pt)
    if institutions.len()>0 {centered([（#unit-lines()）],size:10.5pt,after:7pt,sticky:false)}
  }
  if has-note {footnote(numbering:_=>[],note-lines.join(linebreak()))}
  if present(part("abstract")) {abstract-line("摘要：",part("abstract"))}
  if meta.keywords_list.len()>0 {abstract-line("关键词：",meta.keywords_list.join("；"))}
  if present(field("clc")) {abstract-line("中图分类号：",field("clc"))}
  if present(field("title_en")) {
    centered(field("title_en"),font:latin-serif,size:14pt,weight:"bold",after:6pt)
    if authors.len()>0 {
      centered(authors.map(a=>names(a,en:true)).join(", "),font:latin-serif)
      let en-units=unit-lines(en:true)
      if present(en-units) {centered([(#en-units)],font:latin-serif,size:10pt,after:6pt,sticky:false)}
    }
  }
  if present(part("abstract-en")) {abstract-line("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0 {abstract-line("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  set heading(numbering:"1.1.1")
  show heading: set text(font:zh-strong,weight:"bold",size:10.5pt)
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:3): set text(font:zh-serif)
  show heading: set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading: set block(above:6pt,below:5.25pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption: set text(font:zh-serif,size:10pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:9.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:4.75pt,spacing:4.75pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:5.25pt,below:5.25pt)
  part("body")
  if present(part("appendix")) {
    {
      let ap-content=part("appendix")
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
  if not meta.is_blind and present(part("acknowledgements")) {
    heading(numbering:none)[致谢]
    part("acknowledgements")
  }
  if present(part("bibliography")) {
    heading(numbering:none)[参考文献：]
    set par(justify:false)
    render-bib(part("bibliography"),size:9.5pt,leading:5pt,entry-spacing:5pt)
  }
}
