#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.5pt
  let pitch=20pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:63.8pt,right:70.8pt),numbering:"1")
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let centered(c,font:zh-sans,size:12pt,weight:"regular",gap:lead)=block(width:100%,above:gap,below:gap,sticky:true,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
    c
  }))
  let titleblock()={
    centered(meta.title,font:zh-sans,size:22pt,gap:20pt)
    if g("subtitle")!=""{centered(g("subtitle"),font:zh-sans,size:16pt,gap:lead)}
    v(10pt)
  }
  let field(label,c,indent:0pt)=if c not in (none,"",[]){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:(amount:indent,all:true),leading:lead,spacing:lead,justify:false)
      [#strong(label)#c]
    })
  }
  if not meta.is_blind and (authors.len()>0 or g("funding")!="" or g("corresponding_author")!=""){
    titleblock()
    {
      set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
      field([姓名：],authors.map(a=>a.name).join("；"))
      field([通讯作者：],g("corresponding_author"))
      field([性别：],g("gender"))
      field([身份证号：],g("identity_number"))
      if authors.len()>0{
        let entries=authors.filter(a=>a.affiliation_list.len()>0).map(a=>[#a.name：#a.affiliation_list.map(u=>u.name).dedup().join("；")])
        if entries.len()>0{field([工作单位：],entries.join(linebreak()))}
      }
      field([职务：],g("position"))
      field([职称：],g("academic_title"))
      field([最高学历：],g("education"))
      field([研究方向：],g("research_interests"))
      field([主要研究成果：],g("achievements"))
      field([通讯地址（邮编）：],g("address"))
      field([联系电话：],g("phone"))
      let mail=authors.filter(a=>a.at("email",default:"") not in ("",none)).map(a=>[#a.name：#a.email])
      if mail.len()>0{field([电子邮箱：],mail.join("；"))}
      field([资助情况：],g("funding"))
      if has("acknowledgements"){field([致谢：],s("acknowledgements"))}
    }
    pagebreak(weak:true)
  }
  titleblock()
  if has("abstract"){field([内容摘要：],s("abstract"),indent:2em)}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join(h(1em)),indent:2em)}
  if g("classification")!=""{
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:false)
      [#strong[中图分类号：]#g("classification")#h(3em)#strong[文献标识码：]A]
    })
  }else if has("abstract"){field([文献标识码：],[A],indent:2em)}
  let section(..nums)={
    let p=nums.pos()
    let x=p.last()
    if p.len()==1{[#numbering("一",x)、]}
    else if p.len()==2{[（#numbering("一",x)）]}
    else if p.len()==3{[#x. ]}
    else{[（#x）]}
  }
  set heading(numbering:section)
  show heading:h=>context{
    let intro=h.level==1 and h.body in ([引言],[引 言],[引　言])
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if h.level==1{10pt}else{lead},below:if h.level==1{10pt}else{lead},{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      if h.level==1{align(center,text(font:zh-sans,size:14pt,weight:"bold",[#n#h.body]))}
      else{pad(left:2em,[#n#h.body])}
    })
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.where(kind:table):f=>{
    show block.where(above:.35em):set block(width:100%)
    f
  }
  show figure.caption:set text(font:zh-sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let content-body=s("body")
    let unnumbered-parent=false
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading{
        if item.depth==1{unnumbered-parent=item.body in ([引言],[引 言],[引　言])}
        if item.depth==1 and unnumbered-parent{{set heading(numbering:none);item}}else{item}
      }else{item}
    }
  if has("appendix"){render-appendix(s("appendix"))}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans)[参考文献：])
    {
      set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:false)
      set text(size:10.5pt)
      let manual=s("bib_manual")
      if manual not in (none,[]){manual}
      for e in s("bib_entries"){
        let entry=if e.label==none{e.body}else{[#e.label #e.body]}
        [#par(entry)#if e.target!=none{label(e.target)}]
      }
    }
  }
  if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:14pt,weight:"bold",gap:20pt)}
  if has("abstract-en"){field([Abstract: ],s("abstract-en"),indent:2em)}
  if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("，"),indent:2em)}
  field([JEL Classification: ],g("jel_classification"),indent:2em)
}
