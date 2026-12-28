#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let face=zh-serif+latin-serif
  let sans=zh-sans+latin-serif
  let authors=if meta.is_blind {()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).dedup()
  let en-unit(n)=all-units.find(u=>u.name==n and u.at("name_en",default:"")!="")
  let grant=not meta.is_blind and g("funding")!=""
  let correspondents=authors.filter(a=>a.at("corresponding",default:false))
  let plain(c,fs:9.47pt,pitch:14.25pt,gap:0pt,where:left,weight:"regular",font:face)=block(width:100%,above:gap,below:gap,align(where,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    c
  }))
  let byline(en:false)=authors.filter(a=>not en or a.at("name_en",default:"")!="").map(a=>[
    #if en {a.name_en}else{a.name}
    #super([
      #if units.len()>1 {a.affiliation_list.map(u=>str(units.position(n=>n==u.name)+1)).dedup().join(",")}
      #if not en and a.at("corresponding",default:false) {text("†")}
    ])
  ]).join(if en {[, ]}else{[　]},last:if en {[ and ]}else{[　]})
  let unitlines(en:false)=units.enumerate().filter(((i,n))=>not en or en-unit(n)!=none).map(((i,n))=>[
    (#if units.len()>1 {[#(i+1)　]}#if en{en-unit(n).name_en}else{n})
  ]).join(linebreak())
  set document(title:meta.title,author:authors.map(a=>a.name))
  let head=context {
    let n=counter(page).get().first()
    set text(font:face,size:9.47pt,top-edge:9.47pt,bottom-edge:0pt)
    if n==1 {
      align(center,stack(dir:ttb,spacing:2pt,text(font:zh-kai+latin-serif,weight:"bold",size:14.2pt)[应　用　声　学],text(size:9.47pt)[Journal of Applied Acoustics]))
    }else{
      grid(columns:(30pt,1fr,30pt),align:(left,center,right),
        if calc.rem(n,2)==0{str(n)}else{[]},
        if calc.rem(n,2)==0{[应　用　声　学]}else{[应用声学]},
        if calc.rem(n,2)==1{str(n)}else{[]}
      )
    }
    line(length:100%,stroke:.5pt)
  }
  let frame=(paper:"a4",margin:(x:20.4mm,top:32.5mm,bottom:23mm),header:head,header-ascent:5mm,footer:none)
  set page(..frame,columns:2)
  set columns(gutter:7mm)
  let body-size=10.46pt
  let pitch=16.6pt
  let lead=pitch - body-size
  set text(font:face,size:body-size,lang:"zh",top-edge:body-size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote.entry(separator:line(length:36mm,stroke:.45pt),clearance:9pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:7.97pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let front=block(width:100%,{
    plain([#meta.title#if grant {super(text("*"))}],font:sans,fs:21.92pt,pitch:27pt,gap:14pt,where:center,weight:"bold")
    if authors.len()>0{plain(byline(),font:zh-fangsong+latin-serif,fs:13.95pt,pitch:20pt,gap:9pt,where:center)}
    if units.len()>0{plain(unitlines(),fs:7.84pt,pitch:16.7pt,gap:4pt,where:center)}
    pad(x:19.3pt,{
      if s("abstract")!=[]{plain([#text(font:sans,weight:"bold")[摘要：]#s("abstract")])}
      if meta.keywords_list.len()>0{plain([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
      if g("classification")!="" or g("document_code")!=""{
        plain([#if g("classification")!=""{[#strong[中图法分类号：]#g("classification")　　]}#if g("document_code")!=""{[#strong[文献标识码：]#g("document_code")]}])
      }
    })
    if g("title_en")!=""{plain(g("title_en"),font:latin-serif,fs:11.95pt,pitch:17.5pt,gap:15pt,where:center,weight:"bold")}
    if authors.any(a=>a.at("name_en",default:"")!=""){plain(byline(en:true),font:latin-serif,fs:10.46pt,pitch:17pt,gap:6pt,where:center)}
    if units.any(n=>en-unit(n)!=none){plain(unitlines(en:true),font:latin-serif,fs:7.97pt,pitch:16.2pt,gap:5pt,where:center)}
    pad(x:23.4pt,{
      if s("abstract-en")!=[]{plain([#strong[Abstract:] #s("abstract-en")],font:latin-serif+zh-serif,fs:8.97pt)}
      if meta.keywords_en_list.len()>0{plain([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif+zh-serif,fs:8.97pt)}
    })
  })
  let notes=if not meta.is_blind and (grant or g("biography")!="" or correspondents.any(a=>a.at("email",default:"")!="")){block(width:100%,{
    line(length:36mm,stroke:.45pt)
    if grant{plain([#text("*") #g("funding")],fs:7.97pt,pitch:11.5pt)}
    if g("biography")!=""{plain([作者简介：#g("biography")],fs:7.97pt,pitch:11.5pt)}
    for a in correspondents {if a.at("email",default:"")!=""{plain([† 通信作者　E-mail: #a.email],fs:7.97pt,pitch:11.5pt)}}
  })}else{[]}
  context {
    if measure(front,width:169mm).height+measure(notes,width:169mm).height>565pt {
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:13pt,front)
      if notes!=[]{place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
    }
  }
  let bod=s("body")
  let first=bod.fields().at("children",default:(bod,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)
  let intro=first!=none and first.body in ([引言],[绪论],[前言])
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if intro{ns.at(0)=ns.first()-1}
    if ns.len()<=3{numbering("1.1",..ns)}else{numbering("(1)",ns.last())}
  })
  show heading: h=>block(width:100%,above:if h.level==1{10.5pt}else{6.5pt},below:if h.level==1{10.5pt}else{6.5pt},sticky:true,{
    set par(first-line-indent:0pt,leading:lead)
    text(h,font:sans,size:if h.level==1{11.95pt}else{10.46pt},weight:"bold")
  })
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption: c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set text(size:8.97pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    c
  }))
  show figure.where(kind:image): f=>context {
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or bits.len() < 2 {f}
    else {
      let panel=bits.first()
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Fig. #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{x};tail}
      let carry=block(width:100%,above:10pt,below:10pt,breakable:block.breakable,align(center,{
        panel
        v(5pt)
        f.caption
        set text(size:8.97pt)
        translation
        note
      }))
      if f.scope=="parent" and f.placement!=none {place(top,scope:"parent",float:true,clearance:6pt,carry)}else{carry}
    }
  }
  set table(stroke:(_,y)=>(top:if y==0{.75pt}else{none},bottom:if y==0{.45pt}else{none}),align:left+top,inset:(x:2.5pt,y:2.5pt))
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.where(kind:table): f=>context {
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table {f}
    else{
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Table #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{x};tail}
      let carry=block(width:100%,above:pitch,below:pitch,breakable:measure(t).height>600pt,{
        block(width:100%,sticky:true,above:0pt,below:6pt,{f.caption;align(center,text(size:8.97pt,translation))})
        t
        note
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,carry)}else{carry}
    }
  }
  set math.equation(numbering:"(1)",supplement:[式])
  bod
  if s("appendix")!=[]{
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
  if not meta.is_blind and s("acknowledgements")!=[]{plain([#strong[致谢：]#s("acknowledgements")],fs:10.46pt,pitch:16.6pt,gap:8pt)}
  if slots.at("bib_entries",default:()).len()>0 or s("bibliography") not in ([],none){
    block(sticky:true,plain([参　考　文　献],fs:10.46pt,pitch:16.6pt,where:center,font:sans,weight:"bold",gap:12pt))
    render-bib(s("bibliography"),size:7.84pt,leading:4.4pt,entry-spacing:4.4pt)
  }
}
