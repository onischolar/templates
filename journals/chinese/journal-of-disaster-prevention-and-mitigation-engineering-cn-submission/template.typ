#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let english-authors = authors.filter(a => has(a.at("name_en", default: "")))
  let names(en:false)=(if en { english-authors } else { authors }).map(a=>{
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and nums.len()>0 {super(nums.join(","))}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=aff.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#if units.len()>1 [#str(i+1). ]#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let frame=(width:216mm,height:296mm,margin:(x:23mm,y:25mm),numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:8mm)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.3pt,spacing:4.3pt,justify:true)
  let row(c,size:9pt,font:zh-serif,pos:left,weight:"regular",above:0pt,below:5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,c)
  })
  let front={
    row(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:12pt,sticky:true)
    if authors.len()>0 {row(names(),font:zh-fangsong,size:12pt,pos:center,sticky:true)}
    if units.len()>0 {row([（#addresses()）],pos:center,below:10pt)}
    if has(s("abstract")) {row([#strong[摘要：]#s("abstract")])}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
    if has(m("classification")) or has(m("document_code")) {
      row([#if has(m("classification")) [#strong[中图分类号：]#m("classification")]#if has(m("document_code")) [　#strong[文献标识码：]#m("document_code")]])
    }
    if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
      if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:8pt,below:10pt,sticky:true)}
      if english-authors.len() > 0 {row(names(en:true),font:latin-serif,size:11pt,pos:center,sticky:true)}
      if units.len()>0 and (english-authors.len() > 0 or aff.any(a => has(a.at("name_en", default: "")))) {row([(#addresses(en:true))],font:latin-serif,pos:center,below:10pt)}
      if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10.5pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
    }
  }
  let notes={
    if named and ("funding","author_bio","corresponding_bio").any(k=>has(m(k))) {
      row(line(length:25%,stroke:.45pt),below:2pt)
      for (k,label) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者")) {
        if has(m(k)) {row([#strong[#label：]#m(k)],size:9pt,below:2pt)}
      }
    }
  }
  let body=s("body")
  context {
    let h=measure(front,width:170mm).height
    let n=measure(notes,width:170mm).height
    if not has(body) {
      set page(..frame,columns:1)
      front
      notes
    } else if h + n > 610pt {
      set page(..frame,columns:1)
      if n > 0pt and n < 170pt {
        place(bottom,float:true,clearance:6pt,notes)
        front
      } else {
        front
        notes
      }
    } else {
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if n > 0pt {place(bottom,scope:"parent",float:true,clearance:6pt,notes)}
    }
  }
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  set footnote(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[　])
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if has(s("appendix")) {{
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
  if named and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献：],font:zh-strong,size:11pt,weight:"bold",above:8pt,sticky:true)
    render-bib(refs,size:9pt,leading:4pt,entry-spacing:4pt)
  }
}
