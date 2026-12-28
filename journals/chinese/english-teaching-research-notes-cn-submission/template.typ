#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(v)=v not in (none,"",[],[ ],())
  let has-grant=named and p(get("funding"))
  let plain(c)={set par(first-line-indent:0pt,justify:false);c}
  let circle(n)=if n>=1 and n<=20{str.from-unicode(9311+n)}else{numbering("(1)",n)}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:bottom+center)
  // 12pt small-four Song body, 1.25 x 12 = 15pt baseline distance.
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:3pt,spacing:3pt)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{numbering("一、",a.last())}
    else if a.len()==2{numbering("（一）",a.last())}
    else if a.len()==3{numbering("1.",a.last())}
    else if a.len()==4{numbering("（1）",a.last())}
    else{circle(a.last())}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:3pt,below:3pt)
  show heading:h=>pad(left:2em,h)
  set footnote(numbering:n=>if has-grant and n==1{"*"}else{circle(n - int(has-grant))})
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:12pt)
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:table):f=>{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      show block:set block(breakable:true)
      block(width:100%,sticky:true,above:8pt,below:5pt,f.caption)
      t
      parts.slice(1).join()
      v(8pt)
    }
  }
  set table(stroke:.5pt,align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)",number-align:end)
  align(center,plain(block(width:100%,sticky:true,above:0pt,below:9pt,text(font:zh-serif,size:14pt,[#meta.title#if has-grant{footnote(get("funding"))}]))))
  if named and authors.len()>0{
    block(width:100%,below:8pt,{
      set text(size:10.5pt)
      set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
      for a in authors{
        let units=a.affiliation_list.map(u=>u.name).filter(p).dedup()
        align(center,[#if units.len()>0{[#units.join("；")　]}#a.name])
      }
    })
  }
  if p(slot("abstract")){plain([#strong[【摘　要】] #slot("abstract")]);parbreak()}
  if meta.keywords_list.len()>0{plain([#strong[【关键词】] #meta.keywords_list.join("；")]);parbreak();v(6pt)}
  slot("body")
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
  if p(slot("notes")){heading(numbering:none)[注释];slot("notes")}
  let manual=(slots.at("bib_manual", default: none))
  if p(manual) or slots.bib_entries.len()>0{
    block(sticky:true,above:8pt,below:3pt,text(weight:"bold",[参考文献：]))
    if slots.bib_entries.any(e=>e.label!=none) and p(manual){render-bib(manual,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:1.8em)}
    if slots.bib_entries.len()>0{
      let sorted=slots.bib_entries.sorted(key:e=>e.order)
      let numeric=slots.bib_entries.any(e=>e.label!=none)
      let entries=if numeric{slots.bib_entries}else{sorted.filter(e=>e.lang!="zh")+sorted.filter(e=>e.lang=="zh")}
      {
        set text(size:10.5pt)
        set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
        for (i,e) in entries.enumerate(){
          grid(columns:(1.5em,1fr),column-gutter:.4em,align:left+top,if numeric{e.label}else{text(str(i+1)+".")},[#par(e.body)#if e.target!=none{label(e.target)}])
        }
      }
    }
    if p(manual) and not slots.bib_entries.any(e=>e.label!=none){render-bib(manual,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:1.8em)}
  }
  // Official Chinese sample does not require a bilingual abstract; render only if provided.
  if p(get("title_en")) or p(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    {
      set text(font:latin-serif,size:12pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
      if p(get("title_en")){align(center,text(size:14pt,get("title_en")));parbreak()}
      if p(slot("abstract-en")){[#strong[Abstract:] #slot("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join("; ")]}
    }
  }
  if named and (("contact_address","contact_postcode","contact_phone","contact_email").any(k=>p(get(k))) or authors.any(a=>p(a.at("email",default:"")))) {
    block(width:100%,above:8pt,{
      set text(size:10.5pt)
      set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
      if p(get("contact_address")){[通讯地址：#get("contact_address")];parbreak()}
      if p(get("contact_postcode")){[邮编：#get("contact_postcode")];parbreak()}
      if p(get("contact_phone")){[联系电话：#get("contact_phone")];parbreak()}
      if p(get("contact_email")){[联系邮箱：#get("contact_email")];parbreak()}
      for a in authors.filter(a=>p(a.at("email",default:""))){[#a.name　#(a.email)];parbreak()}
    })
  }
}
