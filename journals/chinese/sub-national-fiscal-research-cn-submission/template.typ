#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let p(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  let author(a)={
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and nums.len()>0 {super(nums.join(","))}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,below:12pt)
  if authors.len()>0 {row(authors.map(a=>author(a)).join("　"),where:center,below:4pt)}
  if units.len()>0 {
    let line=units.enumerate().map(((i,u))=>[#if units.len()>1 {[(#(i+1)) ]}#u]).join("；")
    row(line,size:10.5pt,where:center,below:9pt)
  }
  if has(slot("abstract")) {row([#strong[内容提要：]#slot("abstract")],size:11pt)}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:11pt)}
  if has(p("clc")) {row([#strong[中图分类号：]#p("clc")],size:10.5pt)}
  if signed and has(p("funding")) {row([#strong[基金项目：]#p("funding")],size:10.5pt)}
  if signed and has(p("author_bio")) {row([#strong[作者简介：]#p("author_bio")],size:10.5pt)}
  set heading(numbering:(..args)=>{
    let nums=args.pos()
    if nums.len()==1 {numbering("一、",nums.last())}
    else if nums.len()==2 {numbering("（一）",nums.last())}
    else if nums.len()==3 {numbering("1.",nums.last())}
    else {numbering("（1）",nums.last())}
  },supplement:[节])
  show heading:set block(sticky:true,above:8pt,below:7pt)
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set block(inset:(left:24pt))
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(stroke:(x,y)=>(left:if x>0 {0.4pt}else{none},right:none,top:0.5pt,bottom:0.5pt),align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  slot("body")
  if signed and has(slot("acknowledgements")) {
    heading(numbering:none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("appendix")) {
    {
      let ap-content=slot("appendix")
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
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering:none)[参考文献]
    render-bib(slot("bibliography"),size:10.5pt,leading:4pt,hanging-indent:2em)
  }
  if signed and has(p("correspondence")) {row([#strong[联系方式：]#p("correspondence")],size:10.5pt,above:7pt)}
}
