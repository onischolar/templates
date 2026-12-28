#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict_zh","anonymous_conflict_zh"), ("conflict_en","anonymous_conflict_en"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(x)=x not in (none,"",[],[ ])
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let trans(u)={
    let a=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let fmt(a,en:false)={
    let name=if en{let parts=a.name_en.split(" ");if parts.len()>1 {upper(parts.first())+" "+parts.slice(1).join(" ")}else{a.name_en}}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let row(c,fs:9pt,pitch:13.8pt,where:left,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:where==left,leading:pitch - fs,spacing:pitch - fs)
    align(where,c)
  })
  let grant=named and p(get("funding"))
  let contact=if p(get("corresponding")){get("corresponding")}else{au.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")}
  let frame=(paper:"a4",margin:(x:42.55pt,top:42.55pt,bottom:42.55pt),numbering:"1",number-align:center+bottom,footer-descent:35%)
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:36pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:4.5pt,spacing:4.5pt)
  set footnote.entry(separator:line(length:60%,stroke:.45pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  let front=block(width:100%,{
    if p(get("innovation")){row([#strong[创新点：]#get("innovation")],fs:10pt,pitch:15pt,below:7pt)}
    row(meta.title,fs:20.5pt,pitch:27pt,where:center,font:zh-sans,below:8pt)
    if au.len()>0{row(au.map(a=>fmt(a)).join("，"),fs:12pt,pitch:17pt,where:center,font:zh-kai)}
    if units.len()>0{row(units.enumerate().map(((i,u))=>[(#if units.len()>1{[#(i+1). ]}#u)]).join(linebreak()),fs:10.5pt,pitch:14pt,where:center,font:zh-fangsong,below:6pt)}
    pad(x:0pt,{
      if p(slot("abstract")){row([#text(font:zh-sans,weight:"bold")[摘要：]#slot("abstract")],fs:10pt,pitch:15pt,font:zh-kai)}
      if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关 键 词：]#meta.keywords_list.join("；")],fs:10pt,pitch:15pt,font:zh-kai)}
      if p(get("clc")) or p(get("document_code")){row([#if p(get("clc")){[#text(font:zh-sans)[中图分类号：]#get("clc")]}#if p(get("document_code")){[#if p(get("clc")){[　　]}#text(font:zh-sans)[文献标志码：]#get("document_code")]}])}
    })
    if p(get("title_en")){row(get("title_en"),fs:12pt,pitch:15pt,weight:"bold",where:center,font:latin-serif,above:7pt,below:5pt)}
    let en=au.filter(a=>p(a.at("name_en",default:none)))
    if en.len()>0{row(en.map(a=>fmt(a,en:true)).join(", "),fs:10.5pt,pitch:15pt,where:center,font:latin-serif)}
    if units.any(u=>p(trans(u))){row(units.enumerate().filter(((i,u))=>p(trans(u))).map(((i,u))=>[(#if units.len()>1{[#(i+1). ]}#trans(u))]).join(linebreak()),fs:9pt,pitch:12pt,where:center,font:latin-serif,below:6pt)}
    pad(x:0pt,{
      if p(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    })
  })
  let notes=if named and (grant or p(get("first_bio")) or p(contact) or p(get("received_date")) or p(get("accepted_date"))){
    block(width:100%,{
      line(length:35%,stroke:.45pt)
      if p(get("received_date")) or p(get("accepted_date")){row([#if p(get("received_date")){[#strong[收稿日期：]#get("received_date")]}#if p(get("accepted_date")){[#if p(get("received_date")){[　]}#strong[接收日期：]#get("accepted_date")]}],fs:7.5pt,pitch:11pt)}
      if grant{row([#strong[基金项目：]#get("funding")],fs:8pt,pitch:11.2pt)}
      if p(get("first_bio")){row([#strong[第一作者：]#get("first_bio")],fs:8pt,pitch:11.2pt)}
      if p(contact){row([#strong[\*通信作者：]#contact],fs:8pt,pitch:11.2pt)}
    })
  }else{[]}
  context{
    if measure(front,width:510.2pt).height+measure(notes,width:510.2pt).height > 630pt{
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:12pt,front)
      if p(notes){place(bottom,scope:"parent",float:true,clearance:10pt,notes)}
    }
  }
  let body=slot("body")
  set heading(numbering:"1.1.1")
  show heading:set block(sticky:true,above:7pt,below:4.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt)
  show heading.where(level:1):set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-sans,weight:"bold")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  // Force the bridge to expose translated figure titles with the body, then render them under the actual image.
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2 {f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let b=block(width:100%,breakable:block.breakable,above:10pt,below:10pt,{
        align(center,panel);v(4pt);f.caption
        align(center,text(font:latin-serif,size:9pt,eng))
        note
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,b)}else{b}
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
      let head=block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;align(center,text(font:latin-serif,size:9pt,weight:"bold",eng))})
      if f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))
      }else{
        show block:set block(breakable:true)
        head;t;note;v(8pt)
      }
    }
  }
  set table(stroke:none,align:left+top,inset:(x:2.5pt,y:2pt))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  {show heading.where(level:1):it=>if it.body in ([引言],[Introduction]) {block(sticky:true,above:7pt,below:4.5pt,text(font:zh-sans,weight:"bold",it.body));counter(heading).update(0)}else{it};body}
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
  let independent-title(title)={
    heading(numbering:none,level:1,title)
  }
  if p(slot("symbols")) or p(get("symbols_text")) {independent-title([符号注释：]);if p(slot("symbols")){slot("symbols")};if p(get("symbols_text")){get("symbols_text")}}
  if p(slot("declaration")) or p(get("conflict_zh")) or p(get("conflict_en")){independent-title([利益冲突声明/Conflict of Interests]);if p(slot("declaration")){slot("declaration")};if p(get("conflict_zh")){get("conflict_zh")};if p(get("conflict_en")){linebreak();get("conflict_en")}}
  if p(slots.bibliography) or slots.bib_entries.len()>0{
    block(sticky:true,above:10pt,below:8pt,align(left,text(font:zh-sans,size:10.5pt,weight:"bold")[参考文献（References）]))
    let tr=(:)
    if p(get("translated_refs")){
      for ln in get("translated_refs").split("\n"){
        let q=ln.split("=")
        if q.len()>1 and q.first()!=""{tr.insert(q.first(),q.slice(1).join("="))}
      }
    }
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual", default: none)
      for e in slots.bib_entries{
        grid(columns:(1.8em,1fr),column-gutter:.3em,align:left+top,
          if e.label!=none{e.label}else{[]},
          {
            [#par(e.body)#if e.target!=none{label(e.target)}]
            if e.lang=="zh" and p(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
          })
      }
    }else{render-bib(slots.bibliography,size:8pt,leading:3.5pt,entry-spacing:3.5pt)}
  }
}
