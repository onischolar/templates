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
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let all-units=aa.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all-units.dedup(key:u=>u.name)
  let en-unit(n)=all-units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let face=zh-serif
  let sans=zh-sans
  let names(english:false)=aa.filter(a=>not english or has(a.at("name_en",default:""))).map(a=>{
    let n=if english{a.name_en}else{a.name}
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super[\*]}]
  }).join(if english{[, ]}else{h(.8em)})
  let addresses(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u.name)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}#if english{en-unit(u.name).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let row(c,size:10.5pt,font:face,weight:"regular",pos:center,above:5.25pt,below:5.25pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:7.2pt,spacing:7.2pt,justify:pos==left)
    align(pos,c)
  })
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{box(stroke:.35pt,radius:50%,inset:.8pt,text(size:.7em,str(n)))}
  let ank(i)=label("ces-note-"+str(i))
  let unnest(c)=if c.func()==footnote{unnest(c.body)}else if c.has("children"){c.children.map(unnest).join()}else{c}
  let end-c=counter("ces-endnotes")
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(width:600.85pt,height:841.88pt,margin:(x:54pt,top:62pt,bottom:62pt),columns:2,
    numbering:"-1-",number-align:right+bottom,header:{text(size:8pt)[当代教育科学 · 投稿稿];v(1pt);line(length:100%,stroke:.4pt)})
  set columns(gutter:21pt)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.2pt,spacing:7.2pt,justify:true)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  let note-show(n)={
    end-c.step()
    context{
      let i=end-c.get().first()
      [#metadata((i,n.body)) <ces-endnote>#super(link(ank(i),circ(i)))]
    }
  }
  let summary(c)=row(c,size:10.5pt,font:zh-kai,pos:left,above:2pt,below:2pt)
  let front={
    row(meta.title,size:27.5pt,font:zh-sans,above:12pt,below:9pt)
    if aa.len()>0{row(names(),size:12pt,above:3pt,below:7pt)}
    if units.len()>0{row([（#addresses()）],size:10.5pt,font:zh-kai,above:0pt,below:4pt)}
    if has(s("abstract")){summary([#text(font:zh-strong)[摘 要：]#s("abstract")])}
    if meta.keywords_list.len()>0{summary([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
    if named and has(g("funding")){summary([#text(font:zh-strong)[课题来源：]#g("funding")])}
    if named and has(g("author_bio")){summary([#text(font:zh-strong)[作者简介：]#g("author_bio")])}
  }
  place(top,scope:"parent",float:true,front)
  // Body notes are collected in endnotes; do not repeat them underneath full-width figures.
  show: oni-figures.with(layout:p=>{
    if p.above {p.caption; p.body} else {p.body; p.caption}
    if p.translated!=none {block(above:.35em,p.translated)}
    if p.note!=none {block(above:.35em,align(left,text(size:.85em,p.note)))}
  })
  {
    show footnote:n=>note-show(n)
    let hnum(..n)={
      let a=n.pos()
      let i=a.last()
      if a.len()==1{[#numbering("一",i)、]}else if a.len()==2{[（#numbering("一",i)）]}else if a.len()==3{[#i.]}else{[]}
    }
    set heading(numbering:hnum)
    show heading:set block(sticky:true,above:8pt,below:7.2pt)
    show heading:set par(first-line-indent:0pt,justify:false,leading:7.2pt,spacing:7.2pt)
    show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
    show heading.where(level:2):set text(font:zh-kai,weight:"regular")
    show heading.where(level:3):set text(font:zh-serif,weight:"regular")
    show figure:set block(above:7.2pt,below:7.2pt)
    set figure(gap:5pt)
    show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(size:9pt)
    show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    show figure.caption:set align(center)
    show figure.caption.where(position:top):set block(sticky:true)
    set table(align:center+top,inset:(x:3pt,y:2pt))
    show table:set text(size:9pt)
    show table:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    set math.equation(numbering:"(1)",supplement:[式])
    if has(s("body")){s("body")}
    if has(s("appendix")){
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
    if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],pos:left)}
  }
  context{
    let ns=query(<ces-endnote>)
    if ns.len()>0{
      block(width:100%,sticky:true,above:10pt,below:5pt,text(font:zh-strong)[注释])
      set text(font:zh-kai,size:8pt)
      set par(first-line-indent:0pt,hanging-indent:1.3em,leading:7.1pt,spacing:7.1pt,justify:true)
      for n in ns{
        let (i,b)=n.value
        par([#metadata(none)#ank(i)#link(n.location(),circ(i))#h(.4em)#unnest(b)])
      }
    }
  }
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:10pt,below:5pt,text(font:zh-strong)[参考文献])
    {set text(font:zh-kai); render-bib(s("bibliography"),size:8pt,leading:7.1pt)}
  }
  let contact-information={
  if named{
    let mail=if has(g("contact_email")){g("contact_email")}else{aa.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")}
    if has(g("postal_address")) or has(g("postcode")) or has(g("contact_phone")) or has(mail){
      row([#if has(g("postal_address")){[通讯地址：#g("postal_address") ]}
        #if has(g("postcode")){[邮编：#g("postcode") ]}
        #if has(g("contact_phone")){[电话：#g("contact_phone") ]}
        #if has(mail){[电子邮箱：#mail]}],pos:left)
    }
  }
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    set page(columns:1)
    if has(g("title_en")){row(g("title_en"),size:15.7pt,font:latin-serif,weight:"bold",above:12pt,below:8pt)}
    if aa.any(a=>has(a.at("name_en",default:""))){row(names(english:true),size:14pt,font:latin-serif)}
    if units.any(u=>en-unit(u.name)!=none){row([(#addresses(english:true))],size:14pt,font:latin-serif)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:12pt,font:latin-serif,pos:left)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],size:12pt,font:latin-serif,pos:left)}
    contact-information
  }else{contact-information}
}
