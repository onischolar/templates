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
  let abstract-pitch=15.6pt
  let caption-size=9pt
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
      set par(first-line-indent:0pt,leading:abstract-pitch - size,spacing:abstract-pitch - size,justify:true)
      run([#k#x],size,font:font)
    })
  }
  let profiles(en:false)={
    let key=if en{"name_en"}else{"name"}
    let visible=if en{keys.filter(k=>has(translated(k)))}else{keys}
    let marked=people.filter(p=>has(p.at(key,default:none))).map(p=>{
      let ids=p.affiliation_list.map(u=>u.name).filter(k=>k in visible).dedup()
      [#p.at(key)#if keys.len()>1 and ids.len()>0{super(ids.map(index).join(","))}]
    })
    if marked.len()>0{
      center-line(marked.join(if en{", "}else{"，"}),if en{12pt}else{12pt},font:if en{latin-serif}else{zh-serif})
      let units=visible.map(k=>[ #if keys.len()>1{index(k)+". "}#if en{translated(k)}else{k} ])
      if units.len()>0{center-line([（#units.join(if en{"; "}else{"；"})）],tiny,font:if en{latin-serif}else{zh-serif},after:6pt)}
    }
  }
  set document(title:meta.title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:(x:56.7pt,top:70.9pt,bottom:56.7pt),columns:2,header:none,footer:none)
  set columns(gutter:19.9pt)
  set text(font:zh-serif+latin-serif,lang:"zh",size:point,top-edge:point,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let body-nodes=slots.body.at("children",default:(slots.body,))
  let first-heading=body-nodes.find(x=>x.func()==heading and x.at("depth",default:1)==1)
  let is-intro=first-heading!=none and first-heading.body in ([引言],[前言],[绪论])
  let count-head(..nums)={
    let ns=nums.pos()
    if ns.len()>0 and not (ns.first()==1 and is-intro){numbering("1.1",ns.first() - if is-intro{1}else{0},..ns.slice(1))}
  }
  set heading(numbering:count-head)
  show heading:it=>context{
    let h0=query(heading.where(level:1)).at(0,default:none)
    if not (h0!=none and h0.location()==it.location() and it.body in ([引言],[前言],[绪论])){
      block(width:100%,sticky:true,above:if it.level==1{14pt}else{gap},below:if it.level==1{14pt}else{gap},{
        set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
        let ns=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
        run([#ns#if ns!=[]{h(.55em)}#it.body],if it.level==1{12pt}else{point},font:zh-sans,weight:"regular")
      })
    }
  }
  set figure(numbering:"1",gap:4pt)
  show figure:set text(size:tiny/.85)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let native-extra=block.where(above:.35em)
  let caption-run(x,table:false,font:zh-serif)=block(width:100%,sticky:table,above:4pt,align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    run(x,caption-size,font:font)
  }))
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.where(kind:image):it=>context{
    let extras=if it.body.has("children"){it.body.children.last()}else{none}
    let n=it.counter.display(it.numbering)
    show figure.caption.where(position:bottom):cap=>{
      if extras!=none and extras.func()==(context {}).func(){
        set figure.caption(position:top)
        show native-extra:e=>if e.body.func()==align{e}
        extras
      }
      show native-extra:e=>if e.body.func()!=align{caption-run([Fig. #n #e.body],font:latin-serif)}
      cap
    }
    if it.placement!=none{set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));it}else{it}
  }
  let table-style(t,continued:none)={
    let top=t.children.at(0,default:none)
    if top!=none and top.func()==table.header and not t.children.any(x=>x.func() in (table.vline,table.hline,table.footer)){
      let opts=t.fields()
      let cs=opts.remove("children")
      table(..opts,table.header(..if continued==none{()}else{(continued,)},table.hline(stroke:.8pt),..top.children,
        table.hline(stroke:.45pt),repeat:top.at("repeat",default:true)),..cs.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table):it=>context{
    let extras=if it.body.has("children"){it.body.children.last()}else{none}
    let n=it.counter.display(it.numbering)
    let idx=query(figure.where(kind:table)).position(g=>g.location()==it.location())
    let mark=label("oni-table-first-"+str(if idx==none{0}else{idx}))
    show figure.caption:cap=>[#metadata(none)#mark#cap]
    show table:t=>table-style(t,continued:table.cell(colspan:t.columns.len(),inset:0pt,align:center,context{
      let a=query(mark).at(0,default:none)
      let first=if a==none{it.location().page()}else{a.location().page()}
      if here().page()!=first{block(width:100%,inset:(bottom:5pt),run([表#n（续）],caption-size,font:zh-sans,weight:"bold"))}
    }))
    if extras!=none and extras.func()==(context {}).func() and it.caption!=none{
      show native-extra:e=>if e.body.func()==align{e}
      show figure.caption.where(position:top):cap=>{
        cap
        show native-extra:e=>if e.body.func()!=align{caption-run([Table #n #e.body],table:true,font:latin-serif)}
        extras
      }
      it
    }else{it}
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
    ("通信作者：",if named{val("corresponding_author_bio")}else{none}),
    ("",if named{val("correspondence_contact")}else{none}),
    ("引用格式：",if named{val("recommended_citation")}else{none}),
  )
  let notes-front()=if notes.any(n=>has(n.last())){
    let lines=notes.filter(n=>has(n.last())).map(n=>[#text(font:zh-sans,n.first())#n.last()])
    block(above:0pt,below:0pt,footnote(numbering:_=>[],lines.join(linebreak())))
    counter(footnote).update(0)
  }
  let front=block(width:100%,{
    v(15.6pt)
    center-line(meta.title,22pt,font:zh-serif,after:15.6pt)
    profiles()
    field([#text(weight:"bold")[摘要：]],part("abstract"),indent:21pt)
    field([#text(weight:"bold")[关键词：]],meta.at("keywords_list",default:()).join("；"),indent:21pt)
    let codes=(
      if has(val("clc")){[#text(weight:"bold")[中图分类号：]#val("clc")]}else{[]},
      if has(val("document_code")){[#text(weight:"bold")[文献标识码：]#val("document_code")]}else{[]},
      if has(val("article_number")){[#text(weight:"bold")[文章编号：]#val("article_number")]}else{[]},
    ).filter(has)
    if codes.len()>0{field([],codes.join(h(4em)),indent:21pt)}
    if has(val("title_en")) or has(part("abstract-en")) or has(meta.at("keywords_en",default:none)){
      v(10pt)
      center-line(val("title_en"),16pt,font:latin-serif,after:15.6pt)
      profiles(en:true)
      field([#text(weight:"bold")[Abstract: ]],part("abstract-en"),font:latin-serif)
      field([#text(weight:"bold")[Key words: ]],meta.at("keywords_en_list",default:()).join("; "),font:latin-serif)
    }
  })
  let article()={
  part("body")
  if named and has(part("acknowledgements")){
    block(sticky:true,below:gap,run([致谢],caption-size,font:zh-sans,weight:"bold"))
    part("acknowledgements")
  }
  if has(part("appendix")){{
      let ap-content=part("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let starts=ap-items.enumerate().filter(pair=>pair.last().func()==heading and pair.last().depth==1).map(pair=>pair.first())
      let bounds=(0,)+starts.slice(calc.min(1,starts.len()))+(ap-items.len(),)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      },supplement:[附录])
      if starts.len()==0 {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
      }
      for index in range(bounds.len()-1) {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index+1,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        ap-items.slice(bounds.at(index),bounds.at(index+1)).join()
      }
    }}
  if has(part("bibliography")) or has(part("bibliography-en")){
    block(sticky:true,above:gap,below:4pt,run([参考文献：],10.5pt,font:zh-sans,weight:"bold"))
    set text(font:zh-serif+latin-serif,size:caption-size,top-edge:caption-size,bottom-edge:0pt)
    let rows=slots.at("bib_entries",default:())
    let english=if has(part("bibliography-en")){simple(part("bibliography-en")).split("\n")}else{()}
    if rows.len()>0{
      set par(first-line-indent:0pt,hanging-indent:13pt,leading:4pt,spacing:4pt,justify:false)
      slots.at("bib_manual", default: none)
      for (i,e) in rows.enumerate(){
        let key=e.key+" = "
        let separator=if english.any(v=>v.starts-with(key)){key}else{" "+key}
        let translated=if e.lang!="en" and e.type=="article-journal" and e.key!=""{english.find(v=>v.starts-with(separator) and v.len()>separator.len())}else{none}
        let entry=block(below:4pt,sticky:i==rows.len()-2,[
          #if e.label!=none{e.label;[ ]}
          #e.body
          #if translated!=none{
            let roman=translated.slice(separator.len())
            linebreak(); roman
          }
        ])
        if e.target==none{entry}else{[#entry#label(e.target)]}
      }
    }else{render-bib(part("bibliography"),size:caption-size,leading:4pt,entry-spacing:4pt)}
    let matched=rows.map(e=>{
      let key=e.key+" = "
      let separator=if english.any(v=>v.starts-with(key)){key}else{" "+key}
      if e.lang!="en" and e.type=="article-journal" and e.key!=""{english.find(v=>v.starts-with(separator) and v.len()>separator.len())}
    })
    let unmatched=english.filter(v=>v not in (""," ") and v not in matched)
    if unmatched.len()>0{
      block(above:4pt, [未匹配的英文译文（请核对引文键）：#unmatched.map(v=>text(v)).join(linebreak())])
    }
  }
  }
  context{
    let h=measure(front,width:481.9pt).height
    if h < 585pt{
      place(top,scope:"parent",float:true,clearance:8pt,front)
      notes-front()
      article()
    }else{
      set page(columns:1)
      notes-front()
      front
      set page(columns:2)
      article()
    }
  }
}
