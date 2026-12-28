#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let val(k)=meta.at(k,default:none)
  let part(k)=slots.at(k,default:none)
  let has(x)=x not in ("",none,[],())
  let named=not val("is_blind")
  let people=if named{meta.at("authors",default:())}else{()}
  let pool=people.map(p=>p.affiliation_list).flatten().filter(u=>has(u.name))
  let keys=pool.map(u=>u.name).dedup()
  let index(k)=str(keys.position(x=>x==k)+1)
  let translated(k)=pool.filter(u=>u.name==k).map(u=>u.at("name_en",default:none)).find(has)
  let point=10.5pt
  let pitch=15.6pt
  let gap=pitch - point
  let tiny=9pt
  let simple(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(simple).join("")}else if x==[ ]{" "}else if x in (parbreak(),linebreak()){ "\n" }else{""}
  let run(x,size,font:zh-serif,weight:"regular")=text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x)
  let center-line(x,size,font:zh-serif,weight:"regular",after:gap)=if has(x){
    block(width:100%,sticky:true,below:after,align(center,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      run(x,size,font:font,weight:weight)
    }))
  }
  let field(k,x,font:zh-serif,sticky:false,indent:0pt,size:point,after:5.1pt)=if has(x){
    block(width:100%,inset:(x:indent),below:after,sticky:sticky,{
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:true)
      run([#k#x],size,font:font)
    })
  }
  let profiles(en:false)={
    let key=if en{"name_en"}else{"name"}
    let visible=if en{keys.filter(k=>has(translated(k)))}else{keys}
    let marked=people.filter(p=>has(p.at(key,default:none))).map(p=>{
      let ids=p.affiliation_list.map(u=>u.name).filter(k=>k in visible).dedup()
      [#p.at(key)#if keys.len()>1 and ids.len()>0{super(ids.map(index).join(","))}#if p.name==val("corresponding_author_name"){super(text("*"))}]
    })
    if marked.len()>0{
      center-line(marked.join(if en{", "}else{"，"}),if en{point}else{12pt},font:if en{latin-serif}else{zh-serif})
      let units=visible.map(k=>[ #if keys.len()>1{index(k)+". "}#if en{translated(k)}else{k} ])
      if units.len()>0{center-line([(#units.join(if en{"; "}else{"；"}))],tiny,font:if en{latin-serif}else{zh-serif},after:8pt)}
    }
  }
  set document(title:meta.title,author:people.map(p=>p.name))
  let issue-tag(k,end)=if has(val(k)){[第#val(k)#end]}else{[]}
  set page(paper:"a4",margin:(x:56.7pt,top:85.05pt,bottom:56.7pt),header-ascent:27pt,footer:none,header:context{
    let pg=counter(page).get().first()
    set text(font:zh-serif+latin-serif,size:9pt)
    set par(first-line-indent:0pt,spacing:0pt)
    if pg==1{
      stack(dir:ttb,spacing:1.4pt,
        align(center,[贵 金 属，版本状态：投稿]),
        align(center,[Precious Metals]),
        line(length:100%,stroke:.45pt))
    }else{
      let pname=if named and people.len()>0{[#people.first().name#if people.len()>1{[等]}：#meta.title]}else{meta.title}
      grid(columns:(1fr,6fr,1fr),align:(left,center,right),..if calc.odd(pg){(issue-tag("issue_label","期"),pname,str(pg))}else{(str(pg),[贵 金 属],issue-tag("volume_label","卷"))})
      line(length:100%,stroke:.45pt)
    }
  })
  set text(font:zh-serif+latin-serif,lang:"zh",size:point,top-edge:point,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let first-primary(node) = {
    if node.func() == heading and node.at("depth", default: 1) == 1 { node }
    else if node.has("children") {
      node.children.map(first-primary).find(x => x != none)
    }
    else if node.has("body") { first-primary(node.body) }
    else { none }
  }
  let first-raw-heading = first-primary(slots.at("body", default: []))
  let intro=first-raw-heading!=none and first-raw-heading.body in ([引言],[前言],[绪论])
  let count-head(..nums)={
    let ns=nums.pos()
    if not (intro and ns.first()==1){numbering("1.1",ns.first()-if intro{1}else{0},..ns.slice(1))} else { "" }
  }
  set heading(numbering:count-head)
  show heading:it=>context{
    let first=query(heading.where(level:1)).at(0,default:none)
    if not (first!=none and first.location()==it.location() and it.body in ([引言],[前言],[绪论])){
      block(width:100%,sticky:true,above:if it.level==1{12pt}else{gap},below:gap,{
        set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
        let ns=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
        run([#ns#if ns!=[]{h(1em)}#it.body],if it.level==1{12pt}else{point},font:zh-serif,weight:"bold")
      })
    }
  }
  set figure(numbering:"1",gap:4pt)
  show figure:set text(size:tiny/.85)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):set align(left)
  let native-extra=block.where(above:.35em)
  let caption-run(x,table:false,font:zh-serif)=block(width:100%,sticky:table,above:4pt,align(if table{left}else{center},{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    run(x,tiny,font:font)
  }))
  let bilingual-tail(it,n,table:false)={
    let extras=if it.body.has("children"){it.body.children.last()}else{none}
    if extras!=none and extras.func()==(context {}).func() and it.caption!=none{
      show native-extra:e=>if e.body.func()==align{e}
      show figure.caption.where(position:if table{top}else{bottom}):cap=>{
        if table{cap}else{set figure.caption(position:top);show native-extra:e=>if e.body.func()==align{e};extras}
        show native-extra:e=>if e.body.func()!=align{caption-run([#if table{[Tab.]}else{[Fig.]}#n #e.body],table:table,font:latin-serif)}
        if table{extras}else{cap}
      }
      if table and it.placement==none and measure(it,width:170mm).height < 112mm{block(breakable:false,it)}else{it}
    }else{it}
  }
  show figure.where(kind:image):it=>context{
    if it.placement==none{block(above:pitch,below:pitch,breakable:block.breakable,bilingual-tail(it,it.counter.display(it.numbering)))}
    else{set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));bilingual-tail(it,it.counter.display(it.numbering))}
  }
  let table-style(t,continued:none)={
    let top=t.children.at(0,default:none)
    if top!=none and top.func()==table.header and not t.children.any(x=>x.func() in (table.vline,table.hline,table.footer)){
      let opts=t.fields()
      let cs=opts.remove("children")
      table(..opts,table.header(..if continued==none{()}else{(continued,)},table.hline(stroke:.75pt),..top.children,
        table.hline(stroke:.25pt),repeat:top.at("repeat",default:true)),..cs.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  show figure.where(kind:table):it=>context{
    let n=it.counter.display(it.numbering)
    let first=it.location().page()
    show table:t=>table-style(t,continued:table.cell(colspan:t.columns.len(),inset:0pt,align:center,context{
      if here().page()!=first{block(inset:(bottom:4pt),run([表#n（续）],tiny,font:zh-sans,weight:"bold"))}
    }))
    bilingual-tail(it,n,table:true)
  }
  show figure.caption:cap=>context{
    let k=if cap.kind==table{[表]}else{[图]}
    let n=cap.counter.display(cap.numbering)
    caption-run([#k#n#h(.45em)#cap.body],table:cap.kind==table)
  }
  set table(stroke:none,inset:(x:3pt,y:2.5pt),align:(x,_)=>if x==0{left}else{center})
  show table:set text(font:zh-serif+latin-serif,size:tiny,top-edge:tiny,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:line(length:30%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.3pt,spacing:3.3pt,justify:false)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let notes=(
    ("收稿日期：",val("received_date")),
    ("基金项目：",if named{val("funding")}else{none}),
    ("第一作者：",if named{val("first_author_bio")}else{none}),
    ("*通讯作者：",if named{val("corresponding_author_bio")}else{none}),
  )
  if notes.any(n=>has(n.last())){
    let lines=notes.filter(n=>has(n.last())).map(n=>[#text(weight:"bold",n.first())#n.last()])
    block(above:0pt,below:0pt,footnote(numbering:_=>[],lines.join(linebreak())))
    counter(footnote).update(0)
  }
  block(width:100%,{
    center-line(meta.title,18pt,font:zh-sans+latin-serif,weight:"bold",after:12pt)
    profiles()
    field([#text(font:zh-sans)[摘 要：]],part("abstract"),indent:15.75pt)
    field([#text(font:zh-sans)[关键词：]],meta.at("keywords_list",default:()).join("；"),indent:15.75pt)
    let codes=(
      if has(val("clc")){[#text(font:zh-sans)[中图分类号：]#val("clc")]}else{[]},
      if has(val("document_code")){[#text(font:zh-sans)[文献标识码：]#val("document_code")]}else{[]},
      if named and has(val("article_number")){[#text(font:zh-sans)[文章编号：]#val("article_number")]}else{[]},
    ).filter(has)
    if codes.len()>0{field([],codes.join(h(3em)),indent:15.75pt)}
    if has(val("title_en")) or has(part("abstract-en")) or has(meta.at("keywords_en",default:none)){
      v(5pt)
      center-line(val("title_en"),12pt,font:latin-serif,weight:"bold",after:7pt)
      profiles(en:true)
      field([#text(weight:"bold")[Abstract: ]],part("abstract-en"),font:latin-serif,indent:15.75pt)
      field([#text(weight:"bold")[Key words: ]],meta.at("keywords_en_list",default:()).join("; "),font:latin-serif,indent:15.75pt)
    }
  })
  part("body")
  if named and has(part("acknowledgements")){
    block(sticky:true,below:gap,run([致谢],tiny,font:zh-sans,weight:"bold"))
    part("acknowledgements")
  }
  if has(part("appendix")){
    let app-label = [附录]
    let app = part("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if has(part("bibliography")) or has(part("bibliography-en")){
    block(sticky:true,above:gap,below:4pt,run([参考文献：],10.5pt,font:zh-sans,weight:"bold"))
    set text(font:zh-serif+latin-serif,size:tiny,top-edge:tiny,bottom-edge:0pt)
    let rows=slots.at("bib_entries",default:())
    let english=if has(part("bibliography-en")){simple(part("bibliography-en")).split("\n")}else{()}
    if rows.len()>0{
      slots.at("bib_manual", default: none)
      set par(first-line-indent:0pt,hanging-indent:13pt,leading:4pt,spacing:4pt,justify:false)
      for (i,e) in rows.enumerate(){
        let key=e.key+" = "
        let separator=if english.any(v=>v.starts-with(key)){key}else{" "+key}
        let translated=if e.lang=="zh" and e.key!=""{english.find(v=>v.starts-with(separator) and v.len()>separator.len())}else{none}
        let entry=block(below:4pt,sticky:i==rows.len()-2,[
          #if e.label!=none{e.label;[ ]}
          #e.body
          #if translated!=none{linebreak(); translated.slice(separator.len())}
        ])
        if e.target==none{entry}else{[#entry#label(e.target)]}
      }
    }else{render-bib(part("bibliography"),size:tiny,leading:4pt,entry-spacing:4pt)}
    let matched=rows.map(e=>{
      let key=e.key+" = "
      let separator=if english.any(v=>v.starts-with(key)){key}else{" "+key}
      if e.lang=="zh" and e.key!=""{english.find(v=>v.starts-with(separator) and v.len()>separator.len())}
    })
    let unmatched=english.filter(v=>v not in (""," ") and v not in matched)
    if unmatched.len()>0{
      block(above:4pt,[未匹配的英文译文（请核对引文键）：#unmatched.map(v=>text(v)).join(linebreak())])
    }
  }
  {
    let rows=(("联系人","contact_person"),("邮政地址","postal_contact"),("收件单位（机构）名称","receiving_org"),("发票单位","invoice_org"),("电话/手机","contact_phone"),("E-mail","contact_email"))
    if named and rows.any(n=>has(val(n.last()))){
      block(above:12pt,below:5pt,sticky:true,align(center,[稿末请附联系作者详细通信联系信息]))
      set text(font:zh-serif+latin-serif,size:9pt)
      set par(first-line-indent:0pt)
      table(columns:(31%,1fr),stroke:.45pt,inset:6pt,align:(x,_)=>if x==0{center}else{left},
        ..rows.map(n=>(n.first(),val(n.last()))).flatten().map(x=>if x==none{[]}else{x}))
    }
  }
}
