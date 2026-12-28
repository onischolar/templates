#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let good(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(a=>a.name).filter(good).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let indices=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and good(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and indices.len()>0 {super(indices.join(","))}]
  }).join(if en {", "}else{[，]})
  let address(en:false)=units.enumerate().map(((i,u))=>{
    let alt=all.find(a=>a.name==u and good(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and alt!=none {alt.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:57pt,right:57pt,top:79pt,bottom:63pt),columns:2,header:context{
    set text(font:zh-serif,size:9pt)
    let p=counter(page).get().first()
    grid(columns:(1fr,2fr,1fr),align:(left,center,right),[信息与控制],[#if good(m("volume")) [第 #m("volume") 卷]#if good(m("issue")) [ 第 #m("issue") 期]],[#p])
    line(length:100%,stroke:.4pt)
  })
  set columns(gutter:20pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,c)
  })
  let abstract-panel(en:false)={
    let a=s(if en {"abstract-en"}else{"abstract"})
    let keywords=if en {meta.keywords_en_list}else{meta.keywords_list}
    let left-section=if good(a) {
      row(if en {[Abstract]}else{[摘要]},font:if en {latin-serif}else{zh-strong},weight:if en {"bold"}else{"regular"},sticky:true,below:2pt)
      row(a,font:if en {latin-serif}else{zh-fangsong},size:if en {9pt}else{10.5pt})
    }
    let right-section={
      if keywords.len()>0 {
        row(if en {[Keywords]}else{[关键词]},font:if en {latin-serif}else{zh-strong},weight:if en {"bold"}else{"regular"},sticky:true,below:2pt)
        for k in keywords {row(k,font:if en {latin-serif}else{zh-fangsong},size:if en {8.8pt}else{10pt},below:2pt)}
      }
      if not en {
        if good(m("classification")) {row([*中图法分类号：*#m("classification")],size:10pt)}
        if good(m("document_type")) {row([*文献标志码：*#m("document_type")],size:10pt)}
      }
    }
    context {
      if measure(left-section,width:340pt).height < 330pt and measure(right-section,width:128pt).height < 330pt and good(a) and (keywords.len()>0 or (not en and (good(m("classification")) or good(m("document_type"))))) {
        grid(columns:(3fr,1.15fr),gutter:12pt,align:(left+top,left+top),left-section,right-section)
      }else{
        left-section
        right-section
      }
    }
  }
  let front={
    if good(m("doi")) or good(m("cstr")) {
      row([#if good(m("doi")) [DOI：#m("doi")]#if good(m("cstr")) [　CSTR：#m("cstr")]],size:9pt,below:10pt)
    }
    row(meta.title,size:17pt,font:zh-strong,sticky:true,above:8pt,below:8pt)
    if authors.len()>0 {row(names(),font:zh-kai,size:12pt,sticky:true)}
    if units.len()>0 {row(address(),size:9.5pt)}
    abstract-panel()
    if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
      if good(m("title_en")) {row(m("title_en"),size:15pt,font:latin-serif,weight:"bold",above:8pt,sticky:true)}
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),size:10pt,font:latin-serif,sticky:true)}
      if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(address(en:true),size:9pt,font:latin-serif)}
      abstract-panel(en:true)
    }
  }
  let notes=()
  if signed {
    if good(m("funding")) {notes.push([基金项目：#m("funding")])}
    if good(m("correspondence")) {notes.push([通信作者：#m("correspondence")])}else{
      let cs=authors.filter(a=>a.at("corresponding",default:false) and good(a.at("email",default:"")))
      if cs.len()>0 {notes.push([通信作者：#cs.map(a=>[#a.name, #a.email]).join("；")])}
    }
    if good(m("received_date")) {notes.push([收稿日期：#m("received_date")])}
  }
  let title-note={
    set text(font:zh-serif,size:8.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    notes.join("　")
  }
  context {
    let tall=measure(front,width:481pt).height+measure(title-note,width:481pt).height > 600pt
    if tall or not good(s("body")) {
      set page(columns:1)
      if notes.len()>0 {
        footnote(numbering:n=>[],title-note)
        counter(footnote).update(0)
      }
      front
    }else{
      place(top,scope:"parent",float:true,front)
      if notes.len()>0 {
        footnote(numbering:n=>[],title-note)
        counter(footnote).update(0)
      }
    }
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(v=>v.func()==heading and v.depth==1)}
  let intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first() - 1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:4.5pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.35em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if good(s("appendix")) {{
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
  if signed and good(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:9pt)}
  let back={
    if good(s("bibliography")) {
      row([参考文献],size:11pt,font:zh-strong,above:8pt,sticky:true)
      render-bib(s("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
    }
    if signed and good(m("author_bio")) {
      row([*作者简介*],font:zh-strong,sticky:true)
      row(m("author_bio"),size:9pt)
    }
    if signed and good(s("author-note")) {
      set figure(numbering:none)
      s("author-note")
    }
  }
  if good(back) {
    context {
      if measure(back,width:481pt).height < 190pt and not good(s("author-note")) {
        place(bottom,scope:"parent",float:true,back)
      }else{
        set page(columns:1)
        back
      }
    }
  }
}
