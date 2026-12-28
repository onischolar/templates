#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show:oni-academic-defaults
  let p(x)=x not in (none,[],[ ],"")
  let get(k)=meta.at(k,default:none)
  let slot(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let en-unit(u)={
    let hit=raw.find(a=>a.name==u and p(a.at("name_en",default:none)))
    if hit!=none{hit.name_en}
  }
  let ca=au.filter(a=>a.at("corresponding",default:false))
  let contact=if p(get("corresponding")){get("corresponding")}else{ca.map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")}
  let author(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>x==y)+1))
    let star=if a in ca{"*"}else{""}
    [#n#if p(star) or (units.len()>1 and ids.len()>0){super(star+(if units.len()>1{ids.join(",")}else{""}))}]
  }
  let full(w,font:zh-serif,size:10.5pt,pitch:15.6pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,w)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  let frame=(paper:"a4",margin:(left:73.7pt,right:51.05pt,top:109.7pt,bottom:42.55pt),header:{
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    set text(top-edge:1em,bottom-edge:0pt)
    align(left,text(font:zh-sans,size:10.5pt,weight:"bold")[复合材料学报])
    v(4.9pt)
    grid(columns:(1fr,auto),align:(left,right),
      text(font:latin-serif,size:9pt,weight:"bold")[Acta Materiae Compositae Sinica],
      text(font:latin-serif,size:9pt)[ISSN 1000-3851　CN 11-1801/TB])
    v(3.3pt)
    line(length:100%,stroke:.75pt)
  },header-ascent:14.7pt,footer:none)
  set page(..frame,columns:2)
  set columns(gutter:22.7pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.8pt,spacing:8.8pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:11pt)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.2pt,spacing:6.2pt)
  let front=block(width:100%,{
    if named and p(get("doi")){full([DOI：#get("doi")],font:latin-serif,size:7.5pt,pitch:13.7pt,below:14.8pt)}
    else{v(22.3pt)}
    full(meta.title,font:zh-sans,size:18pt,pitch:23.15pt,where:center,below:14.7pt)
    if au.len()>0{full(au.map(a=>author(a)).join("，"),font:zh-serif,size:12pt,pitch:17pt,where:center,below:6pt)}
    if units.len()>0{pad(x:24.1pt,full([(#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；"))],size:9pt,pitch:15pt,where:center,below:12pt))}
    pad(x:24.1pt,{
      if p(slot("abstract")){full([#strong[摘　要：]#slot("abstract")],size:9pt,pitch:16.55pt,below:6.3pt)}
      if meta.keywords_list.len()>0{full([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:15pt,below:6pt)}
      if p(get("clc")) or p(get("document_code")){
        full(grid(columns:(1fr,auto),column-gutter:12pt,align:left+top,
          if p(get("clc")){[#strong[中图分类号：]#get("clc")]}else{[]},
          if p(get("document_code")){[#strong[文献标志码：]#get("document_code")]}else{[]}),size:9pt,pitch:15pt,below:9pt)
      }
    })
    if p(get("title_en")){full(get("title_en"),font:latin-serif,size:15pt,pitch:19pt,where:center,weight:"bold",above:14pt,below:9.5pt)}
    let ena=au.filter(a=>p(a.at("name_en",default:none)))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:10.5pt,pitch:15pt,where:center,below:5.5pt)}
    if units.any(u=>p(en-unit(u))){full([(#units.enumerate().filter(((i,u))=>p(en-unit(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u)]).join([;#linebreak()]))],font:latin-serif,size:9pt,pitch:15pt,where:center,below:12pt)}
    pad(x:24.1pt,{
      if p(slot("abstract-en")){full([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:9pt,pitch:15pt,below:6pt)}
      if meta.keywords_en_list.len()>0{full([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:15pt,below:9pt)}
    })
  })
  let notes=block(width:100%,{
    if named{
      let dates=(("received","收稿日期："),("revised","修回日期："),("accepted","录用日期："),("online_date","网络首发时间：")).filter(((k,s))=>p(get(k)))
      if dates.len()>0{full(dates.map(((k,s))=>[#strong(s)#get(k)]).join("；"),size:7.5pt,pitch:13.7pt,below:6.2pt)}
      let fields=(("网络首发地址：",get("online_url"),zh-serif),("基金项目：",get("funding"),zh-serif),("",get("funding_en"),latin-serif),("通信作者：",contact,zh-serif),("引用格式：",get("citation_zh"),zh-serif),("",get("citation_en"),latin-serif))
      for (k,value,font) in fields{if p(value){full([#strong(k)#value],font:font,size:7.5pt,pitch:13.7pt,below:6.2pt)}}
    }
  })
  let body=slot("body")
  let first=body.fields().at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([引言],[绪论],[前言])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro{n.at(0)=n.first() - 1}
    if intro and n.first()==0 {[]}else{numbering("1.1",..n)}
  })
  show heading:set block(sticky:true,above:8.8pt,below:8.8pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set block(above:12pt,below:8.8pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption.where(kind:table):set text(font:zh-serif,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2{
      let panel-and-title=block(width:100%,breakable:block.breakable,above:8pt,below:8pt,{align(center,f.body);if f.caption!=none{f.caption}})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,panel-and-title)}else{panel-and-title}
    }
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let panel-and-title=block(width:100%,breakable:block.breakable,above:8pt,below:8pt,{align(center,panel);v(4pt);f.caption;full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center);note})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,panel-and-title)}else{panel-and-title}
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Table #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let head=block(width:100%,sticky:true,above:7pt,below:5pt,{f.caption;full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center)})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))}
      else{show block:set block(breakable:true);head;t;note;v(7pt)}
    }
  }
  set table(stroke:none,align:left+top,inset:(x:2.3pt,y:2pt))
  show table:set text(font:latin-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  // Required anonymous research highlights sheet if supplied (review papers may omit).
  if p(slot("highlights")){
    {
      set page(..frame,columns:1)
      set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:12.65pt,spacing:12.65pt,justify:true)
      v(26pt)
      full([论文导读——创新性说明和亮点展示],font:zh-sans,size:16pt,pitch:23.15pt,weight:"bold",where:center,below:38.8pt)
      full(meta.title,font:zh-sans,size:18pt,pitch:23.15pt,where:center,below:29.6pt)
      slot("highlights")
    }
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(heading).update(0)
  }
  context{
    let has-notes=measure(notes,width:470.55pt).height>0pt
    if measure(front,width:470.55pt).height+measure(notes,width:470.55pt).height > 640pt{
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if has-notes{place(bottom,scope:"parent",float:true,clearance:11pt,block(width:100%,{line(length:35%,stroke:.5pt);notes}))}
    }
  }
  body
    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
    if p(slot("appendix")){render-appendix(slot("appendix"), bare:{heading(numbering:none)[附录]})}
    if named and p(slot("acknowledgements")){text(font:zh-kai,size:9pt)[#strong[致谢：]#slot("acknowledgements")]}
  let manual=slots.at("bib_manual", default: none)
  if p(manual) or slots.bib_entries.len()>0{
    block(width:100%,sticky:true,above:8pt,below:5pt,align(left,text(font:zh-sans,size:12pt,weight:"bold")[参考文献：]))
    let tr=(:)
    if p(get("translated_refs")){for ln in get("translated_refs").split("\n"){let v=ln.split("=");if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}}}
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:8.8pt,spacing:8.8pt)
    for e in slots.bib_entries{
      grid(columns:(2.4em,1fr),column-gutter:.3em,align:left+top,
        if e.label!=none{e.label}else{[]},{
          [#par(e.body)#if e.target!=none{label(e.target)}]
          if e.lang=="zh" and p(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
        })
    }
    if p(manual){render-bib(manual,size:10.5pt,leading:8.8pt,entry-spacing:8.8pt)}
  }
}
