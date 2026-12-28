#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-serif,..zh-sans)
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let list(a)=a.at("affiliation_list",default:())
  let units-of(a)=list(a).map(x=>x.at("name",default:"")).filter(x=>x!="").dedup()
  let units=authors.map(units-of).flatten().dedup()
  let english-unit(u)=authors.map(a=>list(a).filter(x=>x.at("name",default:"")==u).map(x=>x.at("name_en",default:""))).flatten().find(x=>x!=none and x!="")
  let frame(c,s:10.5pt,lang:"zh",face:serif)=block(breakable:true,{
    set text(font:face,size:s,lang:lang,top-edge:s,bottom-edge:0pt)
    let gap=if lang=="zh"{11pt-s}else{2pt}
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
    c
  })
  let group(en:false)={
    let key=if en{"name_en"}else{"name"}
    let listed=units
    let enabled=authors.filter(a=>a.at(key,default:"")!="")
    if enabled.len()>0{
      align(center,frame(enabled.map(a=>{
        let connected=units-of(a)
        let marks=connected.dedup().map(u=>str(listed.position(v=>v==u)+1)).join(",")
        [#a.at(key)#if listed.len()>1 and marks!=""{super(marks)}]
      }).join(if en{", "}else{"，"}),s:if en{9pt}else{10pt},lang:if en{"en"}else{"zh"},face:if en{latin-serif}else{serif}))
      for (i,u) in listed.enumerate(){
        let line=if en and units.len()>0{english-unit(u)}else{u}
        if line!=none and line!=""{
          align(center,frame([#if listed.len()>1{[#(i+1). ]}#line],s:9pt,lang:if en{"en"}else{"zh"}))
        }
      }
    }
  }
  let s(k)=slots.at(k,default:[])
  let note=true in (has("funding"),has("author-bios"),g("author_note")!="",g("corresponding_note")!="",g("received")!="",g("advisor_note")!="")
  let firstnotes=if not blind and note {
    set text(font:serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    line(length:35mm,stroke:.4pt)
    if g("received")!=""{[#strong[收稿日期：]#g("received")];parbreak()}
    if has("funding"){[#strong[基金项目：]#slots.funding];parbreak()}
    if g("author_note")!="" { [#strong[作者简介：]#g("author_note")];parbreak() }
    if g("advisor_note")!="" { [#g("advisor_note")];parbreak() }
    if has("author-bios"){slots.at("author-bios");parbreak()}
    if g("corresponding_note")!="" { [#strong[通信作者：]#g("corresponding_note")] }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22.5mm,y:26mm),columns:1,numbering:none)
  set text(font:serif,size:9.5pt,lang:"zh",top-edge:9.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:19pt,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  let heads(..nums)={
    let n=nums.pos()
    if n.len()==2 and n.first()==0{""}else if n.len()<=2{n.map(str).join(".")}else if n.len()==3{str(n.last())+")"}else{numbering("a)",n.last())}
  }
  let plaintext(c)={
    if c.has("text"){c.text}
    else if c.has("children"){c.children.map(plaintext).join("")}
    else if c.has("body"){plaintext(c.body)}
    else{""}
  }
  set heading(numbering:heads)
  show heading:it=>context{
    let n=counter(heading).at(it.location())
    let intro=it.numbering!=none and it.level==1 and n.first()==1 and plaintext(it.body) in ("引言","前言","绪论","Introduction")
    if intro {counter(heading).update(0)}else{
      let fs=if it.level==1{13pt}else{10pt}
      let gap=if it.level==1{7pt}else{3.5pt}
      set par(first-line-indent:0pt,leading:gap,spacing:gap)
      block(sticky:true,above:gap,below:4pt,text(font:sans,size:fs,top-edge:fs,weight:"bold",[
        #if it.numbering!=none{let label=numbering(it.numbering,..n);if label!=""{[#label#h(.72em)]}}#it.body
      ]))
    }
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set text(size:7.5pt)
  show figure.where(kind:table):set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:serif,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption.where(position:top):set text(font:sans,weight:"bold")
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif,size:8pt)[Fig.#if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()
      }
      c
    }
    f
  }
  show figure.where(kind:table):f=>{
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(c=>c.func()==table.hline){
        let trans=if bilingual{
          table.cell(colspan:row.children.len(),inset:0pt,context if here().page()==f.location().page(){
            show block.where(above:.35em):it=>if it.body.func()!=align{
              context align(center,text(font:latin-serif,size:8pt,weight:"bold")[Tab.#f.caption.counter.display(f.caption.numbering) #it.body])
            }
            parts.last()
          })
        }else{table.cell(colspan:row.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(trans,table.hline(stroke:.75pt),..row.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
    }
    f
  }
  show regex("[!-~]{43,}"):it=>it.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  let front()={
    align(center,frame(text(font:sans,weight:"bold",meta.title),s:20pt,lang:"en"))
    v(7pt);group()
    v(9pt)
    if has("abstract"){frame([#text(font:sans,weight:"bold")[摘要：]#s("abstract")],s:9pt)}
    if meta.keywords_list.len()>0{frame([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],s:9pt)}
    if g("clc")!=""{frame([#strong[中图分类号：]#g("clc")],s:9pt)}
    if g("title_en")!="" or has("abstract-en"){
      v(12pt)
      if g("title_en")!=""{align(center,frame(g("title_en"),s:18pt,lang:"en"))}
      group(en:true)
      v(8pt)
      if has("abstract-en"){frame([#strong[Abstract: ]#s("abstract-en")],s:10pt,lang:"en")}
      if meta.keywords_en_list.len()>0{frame([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],s:10pt,lang:"en")}
    }
  }
  front()
  v(10pt)
  if not blind and note {place(bottom,scope:"parent",float:true,clearance:7pt,block(width:100%,firstnotes))}
  slots.body
  if not blind and has("acknowledgements"){heading([致谢],numbering:none);s("acknowledgements")}
  if s("bibliography") not in (none,[]){heading([参考文献],numbering:none);render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)}
  if has("appendix"){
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
}
