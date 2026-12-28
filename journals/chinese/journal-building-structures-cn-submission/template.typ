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
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-serif,..zh-sans)
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let split(s)=s.split(regex("\s*[；;]\s*")).filter(v=>v!="")
  let affmap=meta.at("affiliations",default:()).map(a=>if repr(a).starts-with("\""){a}else{a.name})
  let units-of(s)={
    if s==""{()}
    else if s in affmap{(s,)}
    else{
      let lead=affmap.sorted(key:x=>0-x.len()).find(x=>s.starts-with(x+", "))
      if lead==none{split(s)}else{(lead,)+units-of(s.slice(lead.len()+2))}
    }
  }
  let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()).flatten().dedup()
  let fallback-units=authors.map(a=>a.at("affiliation_list",default:()).map(x=>x.at("name_en",default:"")).filter(x=>x!="")).flatten().dedup()
  let english-unit(u)=authors.map(a=>{
    let i=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup().position(v=>v==u)
    if i==none{""}else{a.at("affiliation_list",default:()).find(x=>x.name==u).at("name_en",default:"")}
  }).find(x=>x!="")
  let frame(c,s:10.5pt,lang:"zh",face:serif)=block(breakable:true,{
    set text(font:face,size:s,lang:lang,top-edge:s,bottom-edge:0pt)
    let gap=if lang=="zh"{11pt-s}else{2pt}
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
    c
  })
  let group(en:false)={
    let key=if en{"name_en"}else{"name"}
    let listed=if en and units.len()==0{fallback-units}else{units}
    let enabled=authors.filter(a=>a.at(key,default:"")!="")
    if enabled.len()>0{
      align(center,frame(enabled.map(a=>{
        let connected=if en and units.len()==0{a.at("affiliation_list",default:()).map(x=>x.at("name_en",default:"")).filter(x=>x!="")}else{a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()}
        let marks=connected.dedup().map(u=>str(listed.position(v=>v==u)+1)).join(",")
        [#a.at(key)#if listed.len()>1 and marks!=""{super(marks)}]
      }).join(if en{", "}else{"，"}),s:if en{9pt}else{10pt},lang:if en{"en"}else{"zh"},face:if en{latin-serif}else{zh-fangsong}))
      for (i,u) in listed.enumerate(){
        let line=if en and units.len()>0{english-unit(u)}else{u}
        if line!=none and line!=""{
          align(center,frame([#if listed.len()>1{[#(i+1). ]}#line],s:9pt,lang:if en{"en"}else{"zh"},face:if en{latin-serif}else{zh-fangsong}))
        }
      }
    }
  }
  let s(k)=slots.at(k,default:[])
  let note=true in (has("funding"),has("author-bios"),g("author_note")!="",g("corresponding_note")!="",g("received")!="")
  let firstnotes=if not blind and note {
    set text(font:serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    line(length:35mm,stroke:.4pt)
    if has("funding"){[#strong[基金项目：]#slots.funding];parbreak()}
    if g("author_note")!="" { [#strong[作者简介：]#g("author_note")];parbreak() }
    if g("corresponding_note")!="" { [#strong[通信作者：]#g("corresponding_note")];parbreak() }
    if has("author-bios"){slots.at("author-bios");parbreak()}
    if g("received")!=""{[#strong[收稿日期：]#g("received")]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22.5mm,y:26mm),columns:2,numbering:none)
  set columns(gutter:7mm)
  set text(font:serif,size:9.5pt,lang:"zh",top-edge:9.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:19pt,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  let heads(..nums)={
    let n=nums.pos()
    str(n.first()-1)+if n.len()>1{"."+n.slice(1).map(str).join(".")}else{""}
  }
  set heading(numbering:heads)
  show heading:it=>context{
    let fs=if it.level==1{14pt}else{9.5pt}
    let gap=if it.level==1{7pt}else{3.5pt}
    set par(first-line-indent:0pt,leading:gap,spacing:gap)
    block(sticky:true,above:gap,below:if it.level==1{4pt}else{3pt},text(font:if it.level==2{sans}else{serif},size:fs,top-edge:fs,weight:if it.level==2{"bold"}else{"regular"},[
      #if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.72em)]}#it.body
    ]))
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set text(size:7.5pt)
  show figure.where(kind:table):set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:serif,size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption.where(position:top):set text(font:sans,weight:"bold")
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif,size:9.5pt)[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()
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
              context align(center,text(font:latin-serif,size:9.5pt,weight:"bold")[Table #f.caption.counter.display(f.caption.numbering) #it.body])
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
    if g("clc")!="" or g("doc_code")!=""{frame([#if g("clc")!=""{[#strong[中图分类号：]#g("clc")　]}#if g("doc_code")!=""{[#strong[文献标志码：]#g("doc_code")]}],s:9pt)}
    if g("title_en")!="" or has("abstract-en"){
      v(12pt)
      if g("title_en")!=""{align(center,frame(g("title_en"),s:18pt,lang:"en"))}
      group(en:true)
      v(8pt)
      if has("abstract-en"){frame([#strong[Abstract: ]#s("abstract-en")],s:10pt,lang:"en")}
      if meta.keywords_en_list.len()>0{frame([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],s:10pt,lang:"en")}
    }
  }
  context if measure(front(),width:165mm).height < 440pt{
    place(top,scope:"parent",float:true,clearance:10pt,block(width:100%,front()))
  }else{
    set page(columns:1)
    front()
  }
  if not blind and note {place(bottom,scope:"parent",float:true,clearance:7pt,block(width:100%,firstnotes))}
  slots.body
  if not blind and has("acknowledgements"){heading([致谢],numbering:none);s("acknowledgements")}
  if s("bibliography") not in (none,[]){heading([参考文献],numbering:none);render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)}
  if has("appendix"){render-appendix(s("appendix"))}
}
