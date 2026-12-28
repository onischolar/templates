#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let exists(x)=x not in (none,"",[],[ ])
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let au=if named {meta.authors} else {()}
  let all-units=au.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=all-units.map(x=>x.name).filter(exists).dedup()
  // The editorial instructions give the required components but not measurement rules.
  // The single-column typography follows the author's institution's issue-1 specimen.
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:78pt,top:73pt,bottom:72pt),numbering:"- 1 -",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let centered(c,face:zh-serif,size:10.5pt,pitch:16pt,after:5pt,weight:"regular",sticky:false)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:false)
    align(center,c)
  })
  let author-name(a,en:false)={
    let translated=a.at("name_en",default:"")
    let n=if en and exists(translated){translated}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }
  let affiliations(en:false)={
    let rows=()
    for (i,u) in units.enumerate(){
      let item=all-units.find(x=>x.name==u and exists(x.at("name_en",default:"")))
      let n=if en {if item==none{none}else{item.name_en}} else {u}
      if exists(n){rows.push(if units.len()>1{[#(i+1). #n]}else{n})}
    }
    rows
  }
  let labeled(label,value,face:zh-kai,pitch:16pt,indent:2em,after:0pt)=block(width:100%,above:0pt,below:after,{
    set text(font:face,size:10.5pt)
    set par(first-line-indent:(amount:indent,all:true),leading:pitch - 10.5pt,spacing:pitch - 10.5pt,justify:true)
    [#text(font:zh-strong)[［#label］]#value]
  })
  centered(meta.title,face:zh-strong,size:20pt,pitch:28pt,after:24pt,sticky:true)
  if au.len()>0 {centered(au.map(a=>author-name(a)).join("，"),face:zh-kai,size:14pt,pitch:19pt,after:4pt)}
  let org=affiliations()
  if org.len()>0 {centered([（#org.join("；" + linebreak())）],face:zh-kai,size:11pt,pitch:17pt,after:19pt)}

  // Supplied funding and biography are genuinely printed at the foot of page one.
  // Untitled notes do not consume an ordinary footnote number.
  let notes=()
  if named {
    for (key,label) in (("funding","基金项目"),("author_bio","作者简介"),("contact","联系方式")){
      if exists(m(key)){notes.push([#strong[［#label］]#m(key)])}
    }
  }
  let note-number(n)=numbering("①",calc.max(1,n - if notes.len()>0 {1}else{0}))
  set footnote(numbering:note-number)
  set footnote.entry(separator:line(length:35%,stroke:.45pt),clearance:8pt,indent:0pt,gap:2pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}

  if exists(s("abstract")) {labeled("摘　要",s("abstract"))}
  if meta.keywords_list.len()>0 {labeled("关键词",meta.keywords_list.join("；"))}
  let codes=()
  for (k,label) in (("clc","中图分类号"),("document_code","文献标识码"),("article_number","文章编号")){
    if exists(m(k)){codes.push([#text(font:zh-strong)[［#label］]#m(k)])}
  }
  if codes.len()>0 {
    block(width:100%,below:12pt,{
      set text(font:zh-kai,size:10.5pt)
      set par(first-line-indent:2em,leading:5pt,spacing:5pt)
      codes.join(h(.7em))
    })
  } else {v(10pt)}

  // Current issue numbering scheme, including Chinese parenthesised second-level headings.
  set heading(numbering:(..nums)=>{
    let a=nums.pos()
    if a.len()==1 {numbering("一、",a.last())}
    else if a.len()==2 {numbering("（一）",a.last())}
    else if a.len()==3 {numbering("1.",a.last())}
    else {numbering("（1）",a.last())}
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:9pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:2):set align(left)

  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(font:zh-serif,size:10pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  // Optional supplied source is preserved below either figure or table.
  show: oni-figures.with(layout:p=>{
    if p.above {p.captions}
    p.body
    if not p.above {p.captions}
    if p.note!=none {
      block(width:100%,above:3pt,below:0pt,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
        align(left,[资料来源：#p.note])
      })
    }
    p.footnotes
  })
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
  if exists(s("bibliography")) {
    block(width:100%,above:10pt,below:5pt,sticky:true,[#strong[［参考文献］]])
    render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)
  }
  if exists(m("title_en")){
    v(12pt)
    centered(m("title_en"),face:latin-serif,size:15pt,pitch:20pt,weight:"bold",after:9pt,sticky:true)
    if au.len()>0{centered(au.map(a=>author-name(a,en:true)).join(", "),face:latin-serif,size:11pt,pitch:16pt,after:5pt)}
    let org-en=affiliations(en:true)
    if org-en.len()>0{centered([(#org-en.join("; "))],face:latin-serif,size:10pt,pitch:15pt,after:10pt)}
  }
  if exists(s("abstract-en")){
    set text(font:latin-serif,size:10.5pt)
    block(width:100%,below:5pt,{
      set par(first-line-indent:2em,leading:5pt,spacing:5pt,justify:true)
      [#strong[Abstract: ]#s("abstract-en")]
    })
  }
  if meta.keywords_en_list.len()>0{
    block(width:100%,above:0pt,{
      set text(font:latin-serif,size:10.5pt)
      set par(first-line-indent:2em,leading:5pt,spacing:5pt,justify:true)
      [#strong[Key Words: ]#meta.keywords_en_list.join("; ")]
    })
  }
}
