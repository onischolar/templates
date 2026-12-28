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
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(x)=x!=none and x!="" and x!=[]
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let trans(u)={
    let a=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let fmt(a,en:false)={
    let name=if en{a.name_en}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}]
  }
  let row(c,fs:9pt,pitch:13.8pt,where:left,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:where==left,leading:pitch - fs,spacing:pitch - fs)
    align(where,c)
  })
  let grant=named and p(get("funding"))
  let contact=if p(get("corresponding")){get("corresponding")}else{au.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")}
  let frame=(paper:"a4",margin:(x:56.7pt,top:64pt,bottom:54pt),header:context{
    set text(size:9pt,font:zh-serif)
    grid(columns:(30pt,1fr,30pt),align:(left,center,right),
      if calc.rem(counter(page).get().first(),2)==0{counter(page).display()}else{[]},
      [声　学　技　术],
      if calc.rem(counter(page).get().first(),2)==1{counter(page).display()}else{[]})
    line(length:100%,stroke:.5pt)
  },header-ascent:6pt,footer:none)
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:19.8pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:4.77pt,spacing:4.77pt)
  set footnote.entry(separator:line(length:60%,stroke:.45pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  let front=block(width:100%,{
    row(meta.title,fs:21pt,pitch:27pt,where:center,font:zh-sans,below:10pt)
    if au.len()>0{row(au.map(a=>fmt(a)).join("，"),fs:15pt,pitch:20pt,where:center,font:zh-fangsong)}
    if units.len()>0{row(units.enumerate().map(((i,u))=>[(#if units.len()>1{[#(i+1). ]}#u)]).join(linebreak()),fs:8pt,pitch:11pt,where:center,below:6pt)}
    pad(x:14pt,{
      if p(slot("abstract")){row([#text(font:zh-sans,weight:"bold")[摘要：]#slot("abstract")])}
      if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
      if p(get("clc")) or p(get("document_code")){row([#if p(get("clc")){[#text(font:zh-sans)[中图分类号：]#get("clc")]}#if p(get("document_code")){[　　#text(font:zh-sans)[文献标志码：]#get("document_code")]}])}
    })
    if p(get("title_en")){row(get("title_en"),fs:16pt,pitch:20.2pt,where:center,font:latin-serif,above:9pt,below:6pt)}
    let en=au.filter(a=>p(a.at("name_en",default:none)))
    if en.len()>0{row(en.map(a=>fmt(a,en:true)).join(", "),fs:10.5pt,pitch:15pt,where:center,font:latin-serif)}
    if units.any(u=>p(trans(u))){row(units.enumerate().filter(((i,u))=>p(trans(u))).map(((i,u))=>[(#if units.len()>1{[#(i+1). ]}#trans(u))]).join(linebreak()),fs:8pt,pitch:11pt,where:center,font:latin-serif,below:6pt)}
    pad(x:14pt,{
      if p(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    })
  })
  let notes=if named and (grant or p(get("first_bio")) or p(contact)){
    block(width:100%,{
      line(length:35%,stroke:.45pt)
      if grant{row([#strong[基金项目：]#get("funding")],fs:8pt,pitch:11.2pt)}
      if p(get("first_bio")){row([#strong[作者简介：]#get("first_bio")],fs:8pt,pitch:11.2pt)}
      if p(contact){row([#strong[通信作者：]#contact],fs:8pt,pitch:11.2pt)}
    })
  }else{[]}
  context{
    if measure(front,width:481.9pt).height+measure(notes,width:481.9pt).height > 570pt{
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:12pt,front)
      if p(notes){place(bottom,scope:"parent",float:true,clearance:10pt,notes)}
    }
  }
  let body=slot("body")
  let first=body.fields().at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([引言],[绪论],[前言])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro{n.at(0)=n.first() - 1}
    numbering("1.1",..n)
  })
  show heading:set block(sticky:true,above:10pt,below:4.77pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,weight:"bold")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  // Force the bridge to expose translated figure titles with the body, then render them under the actual image.
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:8.5pt)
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
        align(center,text(font:latin-serif,size:8.5pt,eng))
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
      let head=block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;align(center,text(font:latin-serif,size:8.5pt,weight:"bold",eng))})
      if f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))
      }else{
        show block:set block(breakable:true)
        head;t;note;v(8pt)
      }
    }
  }
  set table(stroke:none,align:left+top,inset:(x:2.5pt,y:2pt))
  show table:set text(size:8.5pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  body
  if p(slot("appendix")){render-appendix(slot("appendix"))}
  if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  let manual=slots.at("bib_manual", default: none)
  if manual not in (none,[],[ ],"") or slots.bib_entries.len()>0{
    block(sticky:true,above:10pt,below:8pt,align(center,text(font:zh-sans,size:9pt,weight:"bold")[参　考　文　献]))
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
      for e in slots.bib_entries{
        grid(columns:(1.8em,1fr),column-gutter:.3em,align:left+top,
          if e.label!=none{e.label}else{[]},
          {
            [#par(e.body)#if e.target!=none{label(e.target)}]
            if e.lang=="zh" and p(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
          })
      }
    }
    if manual not in (none,[],[ ],""){render-bib(manual,size:8pt,leading:3.5pt,entry-spacing:3.5pt)}
  }
}
