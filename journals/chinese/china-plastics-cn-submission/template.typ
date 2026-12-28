#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let p(x)=x not in (none,[],[ ],"",())
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let eu(u)={
    let x=raw.find(a=>a.name==u and p(a.at("name_en",default:"")))
    if x!=none{x.name_en}else{""}
  }
  let ca=au.filter(a=>a.at("corresponding",default:false))
  let author(a,en:false)={
    let n=if en{a.at("name_en",default:"")}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let ids=a.affiliation_list.map(a=>a.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#n#if units.len()>1 and ids.len()>0 or a in ca{super((if units.len()>1{ids.join(",")}else{""})+(if a in ca{"*"}else{""}))}]
  }
  let full(c,font:zh-serif,size:10.5pt,pitch:16pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  // Explicit author instructions require a single-column A4 submission, not
  // the typeset journal's double-column issue header and production marks.
  set page(paper:"a4",margin:(x:56.8pt,top:56.8pt,bottom:56.8pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set block(sticky:true,above:5.5pt,below:5.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>context{
    let before=query(selector(heading).before(h.location())).filter(x=>x.location()!=h.location())
    let after=query(selector(heading).after(h.location())).filter(x=>x.location()!=h.location()).first(default:none)
    if before.len()==0 and repr(h.body) in ("[前言]","[引言]","[绪论]") and (after==none or after.level==1){
      counter(heading).update((0,))
      block(width:100%,sticky:true,above:5.5pt,below:5.5pt,text(font:zh-sans,size:14pt,weight:"bold")[0　前言])
    }else{h}
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8.8pt,top-edge:8.8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  // In the native Oni body, the bilingual continuation of the caption is
  // exposed separately when the figure caption setting is top. Render it
  // below the panel together with the actual numbered Chinese caption.
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.8em))
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,{
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2{
      block(width:100%,above:8pt,below:8pt,{align(center,f.body);if f.caption!=none{f.caption}})
    }else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      block(width:100%,above:8pt,below:8pt,{align(center,panel);f.caption;if p(eng){full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center)};note})
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Tab. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let title=block(width:100%,sticky:true,above:7pt,below:5pt,{f.caption;if p(eng){full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center)}})
      // Tiny tables fit on one page under ordinary circumstances; keep the
      // caption and all rows together. Long tables remain truly pageable.
      if measure(t,width:481.7pt).height+measure(title,width:481.7pt).height+measure(note,width:481.7pt).height <= 150pt{
        block(width:100%,breakable:false,{title;align(center,t);note})
      }else{
        show block:set block(breakable:true)
        title
        align(center,t)
        note
      }
      v(7pt)
    }
  }
  set table(align:left+top,inset:(x:3pt,y:2.5pt),stroke:none)
  show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let front=block(width:100%,{
    full(meta.title,font:zh-sans,size:17pt,pitch:23pt,where:center,weight:"bold",below:22pt,sticky:true)
    if au.len()>0{full(au.map(a=>author(a)).join("，"),font:zh-kai,size:14pt,pitch:19pt,where:center,below:9pt,sticky:true)}
    if units.len()>0{full([（#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；")）],size:9pt,pitch:13pt,where:center,below:15pt,sticky:true)}
    pad(x:27.3pt,{
      if p(s("abstract")){full([#text(font:zh-sans)[摘　要：]#s("abstract")],size:9pt,pitch:13pt,below:4pt,sticky:meta.keywords_list.len()>0)}
      if meta.keywords_list.len()>0{full([#text(font:zh-sans)[关 键 词：]#meta.keywords_list.join("；")],size:9pt,pitch:13pt,below:4pt)}
      let typ=if g("article_type")=="review"{"A"}else{"B"}
      let codes=(("中图分类号：",g("clc")),("文献标识码：",typ),("文章编号：",g("article_number"))).filter(((l,v))=>p(v))
      if codes.len()>0{full(codes.map(((l,v))=>[#text(font:zh-sans,l)#v]).join("　　"),size:9pt,pitch:13pt,below:4pt)}
      if p(g("doi")){full([#strong[DOI:] #g("doi")],font:zh-serif,size:9pt,pitch:13pt)}
    })
    if p(g("title_en")){full(g("title_en"),font:latin-serif,size:14pt,pitch:20pt,where:center,weight:"bold",above:16pt,below:15pt,sticky:true)}
    let ena=au.filter(a=>p(a.at("name_en",default:"")))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:11pt,pitch:15pt,where:center,below:6pt,sticky:true)}
    if units.any(u=>p(eu(u))){full([(#units.enumerate().filter(((i,u))=>p(eu(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#eu(u)]).join("; "))],font:latin-serif,size:9pt,pitch:13pt,where:center,below:16pt,sticky:true)}
    pad(x:27.3pt,{
      if p(s("abstract-en")){full([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9pt,pitch:13pt,below:4pt,sticky:meta.keywords_en_list.len()>0)}
      if meta.keywords_en_list.len()>0{full([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:13pt)}
    })
  })
  let first=if p(g("first_bio")){g("first_bio")}else if au.len()>0 and ca.len()==0{
    let a=au.first()
    if p(a.at("email",default:"")){[#a.name，#a.email]}else{[]}
  }else{[]}
  let cor=if p(g("corresponding")){g("corresponding")}else{ca.map(a=>[#a.name#if p(a.at("email",default:"")){[，#a.email]}]).join("；")}
  let has-notes=p(g("received")) or named and (p(g("funding")) or p(first) or p(cor))
  let notes=block(width:100%,{
    if p(g("received")){full([#text(font:zh-sans)[收稿日期：]#g("received")],size:8.8pt,pitch:13.5pt,below:4.7pt)}
    if named and p(g("funding")){full([#text(font:zh-sans)[基金项目：]#g("funding")],size:8.8pt,pitch:13.5pt,below:4.7pt)}
    if named and p(first){full([#text(font:zh-sans)[第一作者：]#first],size:8.8pt,pitch:13.5pt,below:4.7pt)}
    if named and p(cor){full([#text(font:zh-sans)[\*通信作者：]#cor],size:8.8pt,pitch:13.5pt)}
  })
  front
  if has-notes{place(bottom,float:true,clearance:12pt,block(width:100%,{line(length:35%,stroke:.5pt);notes}))}
  v(12pt)
  s("body")
  if p(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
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
  if named and p(s("acknowledgements")){full([致谢：#s("acknowledgements")],above:8pt)}
  let manual=(slots.at("bib_manual", default: none))
  if p(manual) or slots.bib_entries.len()>0{
    full([参考文献：],font:zh-sans,size:10.5pt,weight:"bold",above:7pt,below:7pt,sticky:true)
    let tr=(:)
    if p(g("translated_refs")){for ln in g("translated_refs").split("\n"){let v=ln.split("=");if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}}}
    set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    for e in slots.bib_entries{
      grid(columns:(2.6em,1fr),column-gutter:.35em,align:left+top,
        if e.label!=none{e.label}else{[]},{
          [#par(e.body)#if e.target!=none{label(e.target)}]
          if e.lang=="zh" and p(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
        })
    }
    if p(manual){render-bib(manual,size:9pt,leading:4pt,entry-spacing:4pt)}
  }
}
