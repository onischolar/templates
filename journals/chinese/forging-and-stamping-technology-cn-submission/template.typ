#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let filled(v) = v not in (none,"",[],[ ])
  let val(k) = meta.at(k,default:"")
  let part(k) = slots.at(k,default:none)
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgnames = affiliations.map(u=>u.name).filter(filled).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let centerline(contents,face:zh-serif,size:10pt,weight:"regular",gap:5pt,sticky:true)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:false)
    align(center,contents)
  })
  let author(a,en:false) = {
    let title=a.at("name_en",default:"")
    if en and filled(title) {title} else {a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in orgnames).dedup()
    if orgnames.len()>1 and ids.len()>0 {super(ids.map(n=>str(orgnames.position(x=>x==n)+1)).join(","))}
  }
  let units(en:false) = {
    let rows=()
    for (i,n) in orgnames.enumerate() {
      let entry=affiliations.find(u=>u.name==n and filled(u.at("name_en",default:"")))
      let v=if en {if entry!=none {entry.name_en}} else {n}
      if filled(v) {rows.push(if orgnames.len()>1 {[#(i+1). #v]} else {v})}
    }
    rows.join(if en {"; "} else {"；"})
  }
  let summary(label,contents,en:false)=block(width:100%,inset:0pt,above:0pt,below:4.5pt,{
    set text(font:if en {latin-serif} else {zh-serif},size:9pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
    text(font:if en {latin-serif} else {zh-strong},weight:"bold",label)
    contents
  })
  centerline(meta.title,face:zh-serif,size:22pt,gap:7.8pt)
  if authors.len()>0 {
    centerline(authors.map(a=>author(a)).join(","),face:zh-serif,size:10.5pt,weight:"bold")
    if orgnames.len()>0 {centerline([（#units()）],size:9pt,sticky:false,gap:7.8pt)}
  }
  if not meta.is_blind {
    let notes=()
    for (key,label) in (("received_date","收稿日期："),("revised_date","修订日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","电子信箱：")) {
      if filled(val(key)) {notes.push([#label#val(key)])}
    }
    if notes.len()>0 {
      place(bottom,float:true,clearance:7pt,block(width:100%,{
        set text(font:zh-serif,size:8.5pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
        line(length:35%,stroke:.5pt)
        for n in notes {n;parbreak()}
      }))
    }
  }
  if filled(part("abstract")) {summary("摘要：",part("abstract"))}
  if meta.keywords_list.len()>0 {summary("关键词：",meta.keywords_list.join("；"))}
  if filled(val("clc")) or filled(val("document_code")) {
    block(width:100%,inset:0pt,below:6pt,{
      set text(size:10pt)
      set par(first-line-indent:0pt,justify:false)
      if filled(val("clc")) {text(font:zh-strong)[中图分类号：];val("clc")}
      if filled(val("document_code")) {h(3em);text(font:zh-strong)[文献标识码：];val("document_code")}
    })
  }
  if filled(val("doi")) {summary("DOI: ",val("doi"),en:true)}
  if filled(val("title_en")) {
    v(7pt)
    centerline(val("title_en"),face:latin-serif,size:10.5pt,weight:"bold",gap:7.8pt)
    if authors.len()>0 {
      centerline(authors.map(a=>author(a,en:true)).join(", "),face:latin-serif,size:9pt,weight:"bold",gap:5pt)
      let n=units(en:true)
      if filled(n) {centerline([( #n )],face:latin-serif,size:9pt,gap:7.8pt,sticky:false)}
    }
  }
  if filled(part("abstract-en")) {summary("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0 {summary("Keywords: ",meta.keywords_en_list.join("; "),en:true)}
  let body=part("body")
  let heads=if filled(body){body.at("children",default:(body,)).filter(x=>x.func()==heading)}else{()}
  let first=heads.first(default:none)
  let next=heads.at(1,default:none)
  let intro=first!=none and first.at("depth",default:1)==1 and first.body in ([引言],[前言],[绪论])
  let concealed=intro and (next==none or next.at("depth",default:1)==1)
  let offset=if intro{1}else{0}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0 {if intro and n.first()==1 and n.len()==1 {none} else {(n.first()-offset,..n.slice(1)).map(str).join(".")}}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:7.8pt,below:5.1pt,sticky:true)
  show heading.where(level:1):it=>if concealed and it.body==first.body{[]}else{it}
  show ref:it=>if intro and it.element!=none and it.element.func()==heading and it.element.body==first.body{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.75em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set align(left)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  set math.equation(numbering:"(1)",number-align:end)
  if filled(body) {body}
  if filled(part("appendix")) {{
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
    }}
  if not meta.is_blind and filled(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
  if filled(part("bibliography")) {
    block(width:100%,above:6pt,below:5pt,sticky:true,text(font:zh-strong,size:9pt,weight:"bold")[参考文献：])
    set par(justify:false)
    render-bib(part("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)
  }
}
