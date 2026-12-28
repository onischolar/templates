#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let song=latin-serif+zh-serif
  let hei=zh-strong
  let fang=zh-fangsong
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:595.35pt,height:810.8pt,margin:(x:56.7pt,y:45.35pt),header:none,footer:none,numbering:none)
  set text(font:song,size:10pt,top-edge:10pt,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,first-line-indent:(amount:20pt,all:true),justify:true)
  set par.line(numbering:n=>text(font:latin-serif,size:8pt,str(n)),number-clearance:9pt,numbering-scope:"document")
  show footnote.entry:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  let units(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation_en"{"name_en"}else{"name"},default:""))
  let all=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let corr=people.find(a=>a.at("corresponding",default:false)==true)
  let revised=not blind and m("revised_manuscript")==true
  let centerline(c,font:song,size:10.5pt,leading:3pt,weight:"regular")=block(width:100%,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(center,text(c,font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt))
  })
  let author-lines(english:false)={
    let key=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(key,default:"")!="")
    if valid.len()>0{
      centerline(valid.map(a=>{
        let nums=units(a,"affiliation").dedup().map(u=>all.position(x=>x==u)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(key)#if nums.len()>0{super([#nums.join(",")])}]
      }).join(if english{", "}else{"，"}),font:if english{latin-serif}else{fang},size:if english{9pt}else{15pt},weight:if english{"bold"}else{"regular"})
      let rows=all.enumerate().map(((i,u))=>{
        let translated=people.map(a=>{
          let j=units(a,"affiliation").position(x=>x==u)
          if j==none{""}else{units(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")
        let value=if english{translated}else{u}
        if value not in (none,""){[#(i+1). #value]}
      }).filter(x=>x!=none)
      if rows.len()>0{v(3pt);centerline(text(style:if english{"italic"}else{"normal"},rows.join(linebreak())),font:if english{latin-serif}else{song},size:8.5pt,leading:3pt)}
    }
  }
  let item(lead,c,english:false)=if c not in (none,"",[]){
    block(width:100%,above:3pt,below:0pt,{
      let size=if english{10pt}else{8.5pt}
      set text(font:if english{latin-serif}else{song},size:size,top-edge:size)
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      [#text(font:if english{latin-serif}else{hei},size:if english{10pt}else{9pt},weight:"bold",lead)#c]
    })
  }
  let notes=if blind{()}else{
    let first=people.at(0,default:(:))
    let a-bio(a)=if a not in (none,(:)) and (a.at("biography",default:"")!="" or a.at("email",default:"")!=""){
      [#a.name#if a.at("biography",default:"")!=""{[，#a.biography]}#if a.at("email",default:"")!=""{[，E-mail：#link("mailto:"+a.email)]}]
    }else{[]}
    let first-bio=if s("first-author-bio")!=[]{s("first-author-bio")}else{a-bio(first)}
    let corr-bio=if s("corresponding-bio")!=[]{s("corresponding-bio")}else{a-bio(corr)}
    (
      if revised and (m("received")!="" or m("preprint")!=""){[
        #if m("received")!=""{[#text(font:hei,weight:"bold")[收稿日期：]#m("received")　]}
        #if m("preprint")!=""{[#text(font:hei,weight:"bold")[预印本：]#m("preprint")]}
      ]},
      if s("funding")!=[]{[#text(font:hei,weight:"bold")[基金项目：]#s("funding")]},
      if first-bio!=[]{[#text(font:hei,weight:"bold")[第一作者简介：]#first-bio]},
      if corr-bio!=[] and corr!=first{[#text(font:hei,weight:"bold")[通信作者简介：]#corr-bio]},
    ).filter(x=>x!=none)
  }
  if notes.len()>0{
    place(bottom,float:true,clearance:6pt,block(width:100%,{
      set par.line(numbering:none)
      set text(size:7.5pt,top-edge:7.5pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      notes.join(parbreak())
    }))
  }
  centerline(meta.title,font:hei,size:20pt,leading:7pt)
  if people.len()>0{v(5pt);author-lines()}
  if s("abstract")!=[]{v(5pt);item([摘 要：],s("abstract"))}
  if meta.keywords_list.len()>0{item([关键词：],meta.keywords_list.join("，"))}
  if m("clc")!=""{item([中图分类号：],m("clc"))}
  if revised and m("cite_as")!=""{item([引用格式：],m("cite_as"))}
  if revised and m("doi")!=""{item([DOI：],m("doi"))}
  v(10pt)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  show heading:set block(sticky:true,above:3pt,below:3pt)
  show heading.where(level:1):set text(font:song,size:14pt,top-edge:14pt,weight:"regular")
  show heading.where(level:2):set text(font:hei,size:10pt,top-edge:10pt,weight:"bold")
  show heading.where(level:3):set text(font:song,size:10.5pt,weight:"regular")
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{37,}"):x=>x.text.clusters().chunks(10).map(v=>v.join()).join(sym.zws);l}
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:song,size:9pt,top-edge:9pt)
  show figure.caption.where(position:top):set text(font:hei,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):c=>block(sticky:true,c)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):x=>if x.body.func()==align{x}else{
        context centerline([Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #x.body],font:latin-serif,size:8pt)
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let hdr=t.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cap=if bilingual{table.cell(colspan:hdr.children.len(),inset:0pt,context if here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context centerline([Table #f.caption.counter.display(f.caption.numbering) #it.body],font:latin-serif,size:9pt)
          }
          parts.last()
        })}else{table.cell(colspan:hdr.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(cap,table.hline(stroke:.6pt),..hdr.children,table.hline(stroke:.35pt)),..t.children.slice(1),table.hline(stroke:.6pt))
      }else{t}
    }
    f
  }
  slots.body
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
  if not blind and s("acknowledgements")!=[]{
    block(above:5pt,{
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      [#text(font:hei,weight:"bold")[志 谢　]#text(font:zh-kai,s("acknowledgements"))]
    })
  }
  if slots.bibliography not in (none,[],[ ]){
    block(sticky:true,above:3pt,below:3pt,text(font:hei,weight:"bold",size:10.5pt)[参考文献 (References)])
    {set text(size:8pt,top-edge:8pt);slots.at("bib_manual", default: none)}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(size:8pt,top-edge:8pt)
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  let parts=(("abstract-objectives","Objective: "),("abstract-methods","Method: "),("abstract-results","Result: "),("abstract-conclusions","Conclusion: "))
  let translated=parts.filter(p=>s(p.first())!=[])
  if m("title_en")!="" or translated.len()>0 or s("abstract-en")!=[] or meta.keywords_en_list.len()>0 or (not blind and s("funding-en")!=[]){
    pagebreak(weak:true)
    if m("title_en")!=""{centerline(strong(m("title_en")),font:latin-serif,size:16pt,leading:5pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(5pt);author-lines(english:true)}
    if translated.len()>0{
      item([Abstract],[],english:true)
      block(sticky:true,above:6pt,text(font:latin-serif,weight:"bold")[Abstract])
      for p in translated{item(p.last(),s(p.first()),english:true)}
    }else if s("abstract-en")!=[]{item([Abstract: ],s("abstract-en"),english:true)}
    if meta.keywords_en_list.len()>0{item([Key words: ],meta.keywords_en_list.join(", "),english:true)}
    if not blind and s("funding-en")!=[]{item([Supported by ],s("funding-en"),english:true)}
  }
}
