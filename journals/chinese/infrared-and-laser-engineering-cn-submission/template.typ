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
  let frame=(paper:"a4",margin:(x:70.9pt,top:72pt,bottom:72pt),header:context {
    let n=counter(page).get().first()
    set text(size:8pt)
    grid(columns:(1fr,auto,1fr),align:(left,center,right),[],if n==1{[红外与激光工程 #linebreak() Infrared and Laser Engineering]}else{[红外与激光工程]},if n>1{str(n)}else{[]})
    line(length:100%,stroke:.45pt)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:20.9pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.1pt,spacing:5.1pt)
  set footnote.entry(separator:line(length:60%,stroke:.45pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  let front=block(width:100%,{
    row(meta.title,fs:16pt,pitch:24pt,where:center,font:zh-serif,weight:"bold",below:12pt)
    if au.len()>0{row(au.map(a=>fmt(a)).join("，"),fs:12pt,pitch:18pt,where:center,font:zh-serif)}
    if units.len()>0{row(units.enumerate().map(((i,u))=>[(#if units.len()>1{[#(i+1). ]}#u)]).join(linebreak()),fs:10.5pt,pitch:15.6pt,where:center,font:zh-serif,below:12pt)}
    pad(x:0pt,{
      if p(slot("abstract")){row([#text(font:zh-sans,weight:"bold")[摘要：]#slot("abstract")],fs:9pt,pitch:15.6pt,font:zh-serif)}
      if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:15.6pt,font:zh-serif)}
      if p(get("clc")) or p(get("document_code")) or p(get("doi")){row([#if p(get("clc")){[#text(font:zh-sans)[中图分类号：]#get("clc")]}#if p(get("document_code")){[#if p(get("clc")){[　　]}#text(font:zh-sans)[文献标识码：]#get("document_code")]}#if p(get("doi")){[　　DOI: #get("doi")]}])}
    })

  })
  let notes=if named and (grant or p(get("received_date")) or p(get("revised_date")) or p(get("first_bio")) or p(get("advisor_bio")) or p(get("corresponding_bio")) or p(contact)){
    block(width:100%,{
      line(length:35%,stroke:.45pt)
      if p(get("received_date")) or p(get("revised_date")){
        row([#if p(get("received_date")){[#strong[收稿日期：]#get("received_date")]}#if p(get("revised_date")){[#if p(get("received_date")){[；]}#strong[修订日期：]#get("revised_date")]}],fs:7.5pt,pitch:12pt)
      }
      if grant{row([#strong[基金项目：]#get("funding")],fs:7.5pt,pitch:12pt)}
      for (k, lab) in (("first_bio","第一作者简介"),("advisor_bio","导师简介"),("corresponding_bio","通信作者简介")){if p(get(k)){row([#strong[#(lab + "：")]#get(k)],fs:7.5pt,pitch:12pt)}}
      if p(contact){row([#strong[通信作者：]#contact],fs:7.5pt,pitch:12pt)}
    })
  }else{[]}
  place(top,scope:"parent",float:true,clearance:10pt,front)
  if p(notes){place(bottom,scope:"parent",float:true,clearance:10pt,notes)}
  let body=slot("body")
  set heading(numbering:(..ns)=>{let n=ns.pos();numbering("1.1.1",n.first() - 1,..n.slice(1))})
  show heading:set block(sticky:true,above:7.8pt,below:7.8pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt)
  show heading.where(level:1):set text(font:zh-sans,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  // Force the bridge to expose translated figure titles with the body, then render them under the actual image.
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:9pt)
  show figure.caption.where(kind:table):set text(font:zh-sans,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):set block(above:10pt,below:10pt)
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2 {f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let b={
        align(center,panel);v(4pt);f.caption
        align(center,text(font:latin-serif,size:9pt,eng))
        note
      }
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
      let eng={show block:b=>if b.body.func()!=align{[Tab. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let head=block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;align(center,text(font:latin-serif,size:9pt,eng))})
      if f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))
      }else{
        show block:set block(breakable:true)
        head;t;note;v(8pt)
      }
    }
  }
  set table(stroke:none,align:center,inset:(x:2.5pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  let main={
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
  }
  let back={
  if p(slots.bibliography) or slots.bib_entries.len()>0{
    block(sticky:true,above:10pt,below:8pt,align(left,text(font:zh-sans,size:10.5pt,weight:"bold")[参考文献：]))
    let tr=(:)
    if p(get("translated_refs")){
      for ln in get("translated_refs").split("\n"){
        let q=ln.split("=")
        if q.len()>1 and q.first()!=""{tr.insert(q.first(),q.slice(1).join("="))}
      }
    }
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
    if slots.bib_entries.len()>0{
      (slots.at("bib_manual", default: none))
      for e in slots.bib_entries{
        grid(columns:(1.8em,1fr),column-gutter:.3em,align:left+top,
          if e.label!=none{e.label}else{[]},
          {
            if e.lang=="zh" and p(tr.at(e.key,default:none)){par(text(font:latin-serif,tr.at(e.key)))}
            [#par(e.body)#if e.target!=none{label(e.target)}]
          })
      }
    }else{render-bib(slots.bibliography,size:9pt,leading:3.5pt,entry-spacing:3.5pt)}
  }
  }
  main
  back
  let english={
    if p(get("title_en")){row(get("title_en"),fs:16pt,pitch:23pt,weight:"bold",where:center,font:latin-serif,above:10pt,below:12pt)}
    let en=au.filter(a=>p(a.at("name_en",default:none)))
    if en.len()>0{row(en.map(a=>fmt(a,en:true)).join(", "),fs:12pt,pitch:18pt,where:center,font:latin-serif)}
    if units.any(u=>p(trans(u))){row(units.enumerate().filter(((i,u))=>p(trans(u))).map(((i,u))=>[(#if units.len()>1{[#(i+1). ]}#trans(u))]).join(linebreak()),fs:10.5pt,pitch:15.6pt,where:center,font:latin-serif,below:9pt)}
    let research=(("objective","Objective"),("methods","Methods"),("results-and-discussions","Results and Discussions"),("conclusions","Conclusions"))
    let review=(("significance","Significance"),("progress","Progress"),("conclusions-and-prospects","Conclusions and Prospects"))
    let seq=if get("article_kind")=="review"{review+research}else{research+review}
    if p(slot("abstract-en")) or seq.any(q=>p(slot(q.first()))){
      row([Abstract],fs:10.5pt,pitch:15.6pt,font:latin-serif,weight:"bold")
      if p(slot("abstract-en")){row(slot("abstract-en"),fs:10.5pt,pitch:15.6pt,font:latin-serif)}
      for q in seq{if p(slot(q.first())){row([#strong[#q.last():] #slot(q.first())],fs:10.5pt,pitch:15.6pt,font:latin-serif)}}
    }
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:15.6pt,font:latin-serif,above:6pt)}
    if named and p(get("funding_en")){row([#strong[Funding projects:] #get("funding_en")],fs:10.5pt,pitch:15.6pt,font:latin-serif)}
  }
  if p(english){context{
    if measure(english,width:210mm - 2 * 70.9pt).height > 297mm - 2 * 72pt{set page(..frame,columns:1);english}
    else{place(bottom,scope:"parent",float:true,clearance:10pt,english)}
  }}
}
