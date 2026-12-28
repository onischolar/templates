#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }
  let full(w,font:zh-serif,size:10.5pt,pitch:15.6pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,w)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  let frame=(paper:"a4",margin:(x:56.7pt,top:79.4pt,bottom:45.35pt),header:context{
    if counter(page).get().first()==1{
      align(center,text(font:zh-sans,size:14pt)[图 学 学 报])
      v(5.6pt)
      align(center,text(font:latin-serif,size:12pt,weight:"bold")[JOURNAL OF GRAPHICS])
      v(.7pt)
    }
    if counter(page).get().first()==1{line(length:100%,stroke:3pt)}else{move(dy:-9.1pt,line(length:100%,stroke:1pt))}
  },header-ascent:1.7pt,footer:none)
  set page(..frame,columns:2)
  set columns(gutter:21.95pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.2pt,spacing:5.2pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:11pt)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  let front=block(width:100%,{
    v(44.3pt)
    full(meta.title,font:zh-sans,size:22pt,pitch:40.4pt,where:center,below:22.6pt)
    if au.len()>0{full(au.map(a=>author(a)).join("，"),font:zh-fangsong,size:14pt,pitch:20pt,where:center,below:9.4pt)}
    if units.len()>0{pad(x:19.85pt,full([(#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；"))],font:zh-fangsong,size:9pt,pitch:16.55pt,where:center,below:15.5pt));v(10.4pt)}
    pad(x:21.4pt,{
      if p(slot("abstract")){full([#strong[摘　要：]#slot("abstract")],font:zh-kai,size:9pt,pitch:16.55pt,below:7.55pt)}
      if meta.keywords_list.len()>0{full([#strong[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:9pt,pitch:16.55pt,below:7.55pt)}
      let row(a,b)=grid(columns:(1fr,1fr),column-gutter:18pt,align:left+top,a,b)
      if p(get("clc")) or p(get("doi")){full(row(if p(get("clc")){[#strong[中图分类号：]#get("clc")]}else{[]},if p(get("doi")){[#strong[DOI：]#get("doi")]}else{[]}),size:9pt,pitch:16.55pt,below:7.55pt)}
      if p(get("document_code")) or p(get("article_number")){full(row(if p(get("document_code")){[#strong[文献标识码：]#get("document_code")]}else{[]},if p(get("article_number")){[#strong[文 章 编 号：]#get("article_number")]}else{[]}),size:9pt,pitch:16.55pt,below:7.55pt)}
    })
    if p(get("title_en")){full(get("title_en"),font:latin-serif,size:14pt,pitch:30.9pt,where:center,weight:"bold",above:25.8pt,below:19.1pt)}
    let ena=au.filter(a=>p(a.at("name_en",default:none)))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:12pt,pitch:18pt,where:center,below:7pt)}
    if units.any(u=>p(en-unit(u))){full([(#units.enumerate().filter(((i,u))=>p(en-unit(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u)]).join([;#linebreak()]))],font:latin-serif,size:7.5pt,pitch:13.7pt,where:center,below:16.5pt)}
    pad(x:21.4pt,{
      if p(slot("abstract-en")){full([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:9pt,pitch:16.55pt,below:7.55pt)}
      if meta.keywords_en_list.len()>0{full([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:16.55pt,below:8pt)}
    })
  })
  let notes=block(width:100%,{
    let cndates=(("received_cn","收稿日期："),("finalized_cn","定稿日期：")).filter(((k,s))=>p(get(k)))
    let endates=(("received_en","Received: "),("finalized_en","Finalized: ")).filter(((k,s))=>p(get(k)))
    if cndates.len()>0{full(cndates.map(((k,s))=>[#strong(s)#get(k)]).join("；"),size:7.5pt,pitch:13.7pt,below:6.2pt)}
    if endates.len()>0{full(endates.map(((k,s))=>[#strong(s)#get(k)]).join("; "),font:latin-serif,size:7.5pt,pitch:13.7pt,below:6.2pt)}
    if named{
      let bio=if p(get("first_bio")){get("first_bio")}else if au.len()>0 and p(au.first().at("email",default:none)){[#au.first().name，E-mail: #au.first().email]}else{[]}
      let fields=(("基金项目：",get("funding"),zh-serif),("Foundation items: ",get("funding_en"),latin-serif),("第一作者：",bio,zh-serif),("First author: ",get("first_bio_en"),latin-serif),("通信作者：",contact,zh-serif),("Corresponding author: ",get("corresponding_en"),latin-serif))
      for (label,value,font) in fields{if p(value){full([#strong(label)#value],font:font,size:7.5pt,pitch:13.7pt,below:6.2pt)}}
    }
  })
  context{
    let has-notes=measure(notes,width:482pt).height>0pt
    if measure(front,width:482pt).height+measure(notes,width:482pt).height>650pt{
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if has-notes{place(bottom,scope:"parent",float:true,clearance:10pt,block(width:100%,{line(length:35%,stroke:.5pt);notes}))}
    }
  }
  let body=slot("body")
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:5.2pt,below:5.2pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:8.7pt,below:8.7pt)
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption.where(kind:table):set text(font:zh-sans,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
    show grid: g=>block(breakable:false,sticky:true,g)
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2{
      let panel-and-title=block(width:100%,above:8pt,below:8pt,{align(center,f.body);if f.caption!=none{f.caption}})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,panel-and-title)}else{panel-and-title}
    }
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let panel-and-title=block(width:100%,above:8pt,below:8pt,{align(center,panel);v(4pt);f.caption;full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center);note})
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
      let head=block(width:100%,sticky:true,above:7pt,below:5pt,{f.caption;full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center,weight:"bold")})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))}
      else{show block:set block(breakable:true);head;t;note;v(7pt)}
    }
  }
  set table(stroke:none,align:left+top,inset:(x:2.3pt,y:2pt))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  body
    if p(slot("appendix")){
      let app-label = [附录]
      let app = slot("appendix")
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
    if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  let manual=slots.at("bib_manual",default:none)
  if p(manual) or slots.bib_entries.len()>0{
    block(width:100%,sticky:true,above:8pt,below:5pt,align(center,text(font:zh-sans,size:8pt,weight:"bold")[参考文献 (References)]))
    let tr=(:)
    if p(get("translated_refs")){for ln in get("translated_refs").split("\n"){let v=ln.split("=");if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}}}
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if p(manual){render-bib(manual,size:8pt,leading:4pt,entry-spacing:4pt)}
    for e in slots.bib_entries{
      grid(columns:(2.4em,1fr),column-gutter:.3em,align:left+top,
        if e.label!=none{e.label}else{[]},{
          [#par(e.body)#if e.target!=none{label(e.target)}]
          if e.lang=="zh" and p(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
        })
    }
  }
}
