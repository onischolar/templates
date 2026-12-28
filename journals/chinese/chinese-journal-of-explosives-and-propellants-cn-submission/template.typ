#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let s(k)=slots.at(k,default:[])
  let ok(v)=v not in (none,[], "")
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(n=>n==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:14.5pt,font:cn,weight:"regular",at:center,above:0pt,below:0pt,indent:0pt)=if ok(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let dual=true
  let fullw=501.75pt
  let colw=(fullw - 21.2pt)/2
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:48.2pt,right:45.35pt,top:65.2pt,bottom:62.35pt),columns:if dual{2}else{1},header:none,footer:none,numbering:none)
  set columns(gutter:21.2pt)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:10pt,gap:4pt)
  show footnote.entry:set text(font:cn,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  let front=block(width:100%,{
    row(meta.title,fs:22pt,pitch:31.2pt,font:hei,below:10pt)
    if authors.len()>0{row(names(),fs:10.5pt,pitch:15.6pt,font:zh-kai,below:5pt);row(addresses(),fs:9pt,pitch:15.6pt,below:14pt)}
    pad(x:21pt,{
      if ok(s("abstract")){row([#text(font:hei,weight:"bold")[摘要：]#s("abstract")],fs:9pt,pitch:15.6pt,font:cn,at:left,indent:0pt)}
      if meta.keywords_list.len()>0{row([#text(font:hei,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:15.6pt,font:cn,at:left,indent:0pt)}
      if ok(g("classification")) or ok(g("document_code")) or ok(g("doi")){
        row([#if ok(g("classification")){[中图分类号：#g("classification")#h(1.2em)]}#if ok(g("document_code")){[文献标识码：#g("document_code")#h(1em)]}#if ok(g("doi")){[DOI：#g("doi")]}],fs:9pt,pitch:15.6pt,font:cn,at:left,indent:0pt)
      }
    })
    if ok(g("title_en")){row(g("title_en"),fs:13pt,pitch:18.2pt,font:latin-serif,weight:"bold",above:12pt,below:5pt)}
    if authors.len()>0{row(names(en:true),fs:10pt,pitch:15.6pt,font:latin-serif);row(addresses(en:true),fs:8.5pt,pitch:15.6pt,font:latin-serif,below:3pt)}
    if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],fs:8.5pt,pitch:15.6pt,font:cn,at:left,indent:0pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:8.5pt,pitch:15.6pt,font:cn,at:left,indent:0pt)}
    v(5pt)
  })
  let note-fields=(("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_bio","通信作者："))
  let notes=if not blind{note-fields.filter(x=>ok(g(x.first()))).map(x=>[#x.last()#g(x.first())])}else{()}
  let note-panel=if notes.len()>0{block(width:100%,{
    set text(font:cn,size:8.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
    line(length:49mm,stroke:.45pt);v(3pt)
    notes.join(linebreak())
  })}else{[]}
  context{
    if measure(front,width:fullw).height+(if notes.len()==0{0pt}else{measure(note-panel,width:fullw).height})+30pt>690pt{
      set page(columns:1);front;if notes.len()>0{note-panel}
    }else{
      place(top,scope:"parent",float:true,clearance:15.6pt,front)
      if notes.len()>0{place(bottom,scope:"parent",float:true,clearance:8pt,note-panel)}
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:hei,size:14pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(sticky:true,above:8pt,below:5.1pt)
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3):set text(size:10.5pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt,weight:"regular")
  let body=s("body")
  let first=body.fields().at("children",default:(body,)).find(x=>x.func()==heading)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:cn,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  let bilingual-tail(tail,n,kind)={
    show block:x=>if x.body.func()!=align{[#kind#h(.3em)#n#h(.6em)#x.body]}
    tail
  }
  let table-note(tail)={show block:x=>if x.body.func()==align{x};tail}
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      let token=("cjep-table",f.location())
      let head=t.children.at(0,default:none)
      let header=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:center,context{
        let anchor=query(metadata).find(x=>x.value==token)
        if anchor!=none and here().page()>anchor.location().page(){
          block(width:100%,above:0pt,below:0pt,{
            text(font:cn,size:9pt)[表#n（续）]
            linebreak()
            text(font:latin-serif,size:8.5pt)[Table #n, Continued]
            v(4pt)
          })
        }
      })
      let rendered={
        block(width:100%,sticky:true,above:15.6pt,below:f.gap,{metadata(token);f.caption;row(bilingual-tail(tail,n,[Table]),fs:8.5pt,pitch:13pt,font:latin-serif)})
        align(center,{
          show block:set block(breakable:true)
          if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
            table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,table.header(header,table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
          }else{t}
        })
        table-note(tail)
        v(15.6pt)
      }
      if f.placement!=none and f.scope=="parent"{
        if measure(block(width:fullw,rendered)).height>690pt{set page(columns:1);rendered}
        else{place(top,scope:"parent",float:true,clearance:4pt,block(width:100%,breakable:false,rendered));place.flush()}
      }else{rendered}
    }
  }
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or bits.len() < 2{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      let parts=block(width:100%,above:14.5pt,below:14.5pt,align(center,{
        bits.first()
        v(f.gap)
        f.caption
        row(bilingual-tail(tail,n,[Fig.]),fs:8.5pt,pitch:13pt,font:latin-serif)
        table-note(tail)
      }))
      if f.placement!=none{place(top,scope:f.scope,float:true,clearance:4pt,parts)}else{parts}
    }
  }
  body
  if ok(s("appendix")){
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
  if not blind and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],at:left,above:8pt)}
  if slots.bib_entries.len()>0 or s("bibliography") not in (none,[],[ ]){
    block(sticky:true,row([参考文献：],font:hei,fs:9pt,pitch:15.6pt,weight:"bold",above:7pt,below:4pt,at:left))
    let manual=slots.at("bib_manual", default: none)
    if manual not in (none,[],[ ]) {render-bib(manual,size:8pt,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:0pt)}
    if slots.bib_entries.len()>0{
      set text(font:cn,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
      let translations=g("references_en").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      let overrides=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      let styled(value)={
        let pieces=value.split("*")
        if calc.rem(pieces.len(),2)==0{text(value)}else{pieces.enumerate().map(((i,x))=>text(x,style:if calc.rem(i,2)==0{"normal"}else{"italic"})).join()}
      }
      for e in slots.bib_entries{
        let own=translations.find(x=>x.first()==e.key)
        let exact=overrides.find(x=>x.first()==e.key)
        let content={
          if exact!=none{styled(exact.last())}else{e.body}
          if own!=none{parbreak();styled(own.last())}
        }
        [#block(width:100%,breakable:false,if e.label==none{set par(hanging-indent:16pt);content}else{grid(columns:(16pt,1fr),align:left+top,e.label,content)})#if e.target!=none{label(e.target)}]
      }
    }
  }
  if ok(s("graphical-abstract")){
    block(sticky:true,row([图文摘要],font:hei,fs:12pt,pitch:15.6pt,at:left,above:8pt,below:5pt))
    s("graphical-abstract")
  }
}
