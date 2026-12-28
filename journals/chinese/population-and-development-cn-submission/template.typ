#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let tr(u)=rec.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let index(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=au.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none))
      .dedup().map(index)
    if has(n){[#n#if units.len()>1 and nums.len()>0{super(nums.map(n=>n+")").join(","))}]}
  }).filter(has).join(if en{", "}else{"　"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or tr(u)!=none).map(u=>
      [#if units.len()>1{[#(index(u))) ]}#if en{tr(u).name_en}else{u}])
    if rows.len()>0{rows.join(linebreak())}
  }
  let row(c,size:10.5pt,pitch:15.75pt,font:zh-serif,where:left,weight:"regular",
    above:0pt,below:0pt,indent:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:indent,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:22mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5pt,spacing:5pt,justify:true)
  row(meta.title,size:21pt,pitch:29pt,font:zh-strong,where:center,below:4pt,sticky:true)
  if has(g("subtitle")){
    row([——#g("subtitle")],font:zh-kai,size:15pt,pitch:21pt,where:center,below:9pt,sticky:true)
  }
  row(names(),font:zh-kai,size:14pt,pitch:20pt,where:center,above:9pt,below:4pt,sticky:true)
  row(addresses(),size:9pt,pitch:14pt,where:center,below:10pt,sticky:true)
  pad(x:15mm,{
    if has(s("abstract")){row([#text(font:zh-strong)[摘要：]#s("abstract")],font:zh-kai,size:9pt,pitch:14.5pt)}
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:9pt,pitch:14.5pt)
    }
    let fields=(
      if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
      if has(g("document_code")){[文献标识码：#g("document_code")]}else{[]},
      if has(g("article_number")){[文章编号：#g("article_number")]}else{[]}
    ).filter(has)
    if fields.len()>0{row(fields.join(h(1em)),size:9pt,pitch:14.5pt)}
    if has(g("doi")){row([DOI: #g("doi")],size:9pt,pitch:14.5pt)}
    row(g("title_en"),font:latin-serif,size:13pt,pitch:19pt,weight:"bold",where:center,
      above:13pt,below:4pt,sticky:true)
    if has(g("subtitle_en")){
      row([—#g("subtitle_en")],font:latin-serif,size:11pt,pitch:16pt,where:center,below:5pt,sticky:true)
    }
    row(names(en:true),font:latin-serif,size:12pt,pitch:17pt,where:center,below:4pt,sticky:true)
    row(addresses(en:true),font:latin-serif,size:9pt,pitch:14.5pt,where:center,below:7pt,sticky:true)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10pt,pitch:15pt)}
    if meta.keywords_en_list.len()>0{
      row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt,pitch:15pt)
    }
  })
  let notes=(
    if has(g("received")){[收稿日期：#g("received")]}else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("first_author")){[作者简介：#g("first_author")]}else{[]}
  ).filter(has)
  if notes.len()>0{
    place(bottom,float:true,clearance:12pt,{
      line(length:33%,stroke:.5pt)
      for n in notes{row(n,size:9pt,pitch:14pt)}
    })
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:3):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  let circle(n)=if n>=1 and n<=20{str.from-unicode(9311+n)}
    else if n>=21 and n<=35{str.from-unicode(12860+n)}
    else if n>=36 and n<=50{str.from-unicode(12941+n)}
    else{numbering("(1)",n)}
  set footnote.entry(separator:line(length:85pt,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.1pt,spacing:6.1pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:18pt,below:18pt)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:end)
  {
    show heading.where(level:1,numbering:"1.1"):h=>if h.body in ([前言],[引言],[绪论],[Introduction]){
      heading(numbering:none,outlined:false,h.body)
      counter(heading).update(0)
    }else{h}
    s("body")
  }
  if has(s("appendix")){{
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
    }}
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],size:12pt,pitch:18pt)}
  if has(s("bibliography")){
    row([参考文献],size:12pt,font:zh-strong,weight:"bold",above:12pt,below:6pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:5pt)
  }
}
