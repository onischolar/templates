#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let nonempty(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let centered(c,font:zh-serif,size:12pt,weight:"regular",after:8pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(center,c)
  })
  let parameter(label,value)={
    if nonempty(value){
      block(width:100%,above:0pt,below:6pt,{
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
        text(font:zh-strong,weight:"bold",label)
        value
      })
    }
  }
  // The submitted identity page is independent; the manuscript itself remains anonymous.
  let separate=not meta.is_blind and (people.len()>0 or ("author_bio","contact_address","corresponding_info","funding").any(k=>nonempty(val(k))))
  if separate{
    centered(meta.title,font:zh-strong,size:18pt,weight:"bold",after:18pt)
    for a in people{
      parameter("作者：",a.name)
      let en=a.at("name_en",default:"")
      if nonempty(en){parameter("英文姓名：",en)}
      let units=a.at("affiliation_list",default:()).map(x=>{
        let n=x.at("name_en",default:"")
        if nonempty(n){[#x.name / #n]}else{x.name}
      }).filter(nonempty)
      if units.len()>0{parameter("单位：",units.join("；"))}
      let email=a.at("email",default:"")
      if nonempty(email){parameter("电子邮箱：",email)}
    }
    parameter("作者简介：",val("author_bio"))
    parameter("通讯地址：",val("contact_address"))
    parameter("联系信息：",val("corresponding_info"))
    parameter("基金项目：",val("funding"))
    if nonempty(part("acknowledgements")){parameter("致谢：",part("acknowledgements"))}
    pagebreak()
  }
  if nonempty(val("column")){centered([·#val("column")·],size:10.5pt)}
  centered(meta.title,font:zh-strong,size:18pt,weight:"bold",after:12pt)
  let summary(label,body,en:false)=block(width:100%,above:0pt,below:8pt,{
    set text(font:if en{latin-serif}else{zh-kai},size:11pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  if nonempty(part("abstract")){summary("摘　要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  let section-number(..args)={
    let a=args.pos()
    let n=a.last()
    if a.len()==1{numbering("一、",n)}
    else if a.len()==2{numbering("（一）",n)}
    else if a.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  }
  set heading(numbering:section-number)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:36%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if nonempty(part("body")){part("body")}
  if nonempty(part("appendix")){{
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
  // Legal citations are notes; only a deliberately entered supplementary manual list is shown.
  if nonempty(part("bib_manual")){
    heading(numbering:none)[补充参考文献]
    part("bib_manual")
  }
  if nonempty(val("title_en")){centered(val("title_en"),font:latin-serif,size:14pt,weight:"bold",after:8pt)}
  if nonempty(part("abstract-en")){summary("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{summary("Key Words: ",meta.keywords_en_list.join("; "),en:true)}
}
