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
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-serif,..zh-sans)
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let split(s)=s.split(regex("\s*[；;]\s*")).filter(v=>v!="")
  let units-for(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let units=authors.map(units-for).flatten().dedup()
  let fallback-units=authors.map(a=>split(a.at("affiliation_en",default:""))).flatten().dedup()
  let english-unit(u)=authors.map(a=>a.at("affiliation_list",default:())).flatten().filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).find(x=>x!="")
  let frame(c,s:10.5pt,lang:"zh",face:serif)=block(breakable:true,{
    set text(font:face,size:s,lang:lang,top-edge:s,bottom-edge:0pt)
    let gap=3.5pt
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
    c
  })
  let group(en:false)={
    let key=if en{"name_en"}else{"name"}
    let listed=if en and units.len()==0{fallback-units}else{units}
    let enabled=authors.filter(a=>a.at(key,default:"")!="")
    if enabled.len()>0{
      align(center,frame(enabled.map(a=>{
        let connected=if en and units.len()==0{split(a.at("affiliation_en",default:""))}else{units-for(a)}
        let marks=connected.dedup().map(u=>str(listed.position(v=>v==u)+1)).join(",")
        [#a.at(key)#if listed.len()>1 and marks!=""{super(marks)}]
      }).join(if en{", "}else{"，"}),s:if en{9pt}else{10pt},lang:if en{"en"}else{"zh"},face:if en{latin-serif}else{serif}))
      for (i,u) in listed.enumerate(){
        let line=if en and units.len()>0{english-unit(u)}else{u}
        if line!=none and line!=""{
          align(center,frame([#if listed.len()>1{[#(i+1). ]}#line],s:9pt,lang:if en{"en"}else{"zh"},face:if en{latin-serif}else{serif}))
        }
      }
    }
  }
  let s(k)=slots.at(k,default:[])
  let cap-word(k)={
    let c=k.clusters()
    if c.len()==0{""}else{upper(c.first())+c.slice(1).join("")}
  }
  let note=true in (has("funding"),has("author-bios"),g("author_note")!="",g("corresponding_note")!="")
  let firstnotes=if not blind and note{
    set text(font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
    line(length:35mm,stroke:.4pt)
    if has("funding"){[#strong[基金项目：]#s("funding")];parbreak()}
    if g("author_note")!=""{[#strong[作者联系方式：]#g("author_note")];parbreak()}
    if g("corresponding_note")!=""{[#strong[通信作者：]#g("corresponding_note")];parbreak()}
    if has("author-bios"){s("author-bios")}
  }
  let abstract(k)={
    show regex("(目的|方法|结果|结论)[：:]"):it=>strong(it)
    show regex("\b(Objective[s]?|Methods?|Results?|Conclusions?)[：:]"):it=>strong(it)
    s(k)
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,y:24mm),numbering:none)
  set text(font:serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:22pt,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let fs=if it.level==1{12pt}else if it.level==2{10.5pt}else{9pt}
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    block(sticky:true,above:if it.level==1{11pt}else{7pt},below:4.5pt,text(font:sans,size:fs,top-edge:fs,weight:"bold",[
      #if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}#it.body
    ]))
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set figure.caption(separator:h(.7em))
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:t=>{
    let row=t.children.at(0,default:none)
    if row!=none and row.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:.75pt),..row.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  show footnote.entry:set par(first-line-indent:0pt)
  align(center,frame(text(font:sans,weight:"bold",meta.title),s:19pt,lang:"en"))
  v(7pt);group()
  v(8pt)
  if has("abstract"){frame([#strong[摘要：]#abstract("abstract")],s:10.5pt)}
  if meta.keywords_list.len()>0{frame([#strong[关键词：]#meta.keywords_list.join("；")],s:10.5pt)}
  if g("title_en")!="" or has("abstract-en"){
    v(10pt)
    if g("title_en")!=""{align(center,frame(text(weight:"bold",g("title_en")),s:15pt,lang:"en"))}
    group(en:true)
    v(7pt)
    if has("abstract-en"){frame([#strong[Abstract: ]#abstract("abstract-en")],s:10.5pt,lang:"en")}
    if meta.keywords_en_list.len()>0{frame([#strong[Keywords: ]#meta.keywords_en_list.map(cap-word).join("; ")],s:10.5pt,lang:"en")}
  }
  if not blind and note{place(bottom,float:true,clearance:7pt,block(width:100%,firstnotes))}
  v(8pt)
  slots.body
  if not blind and has("acknowledgements"){heading([致谢],numbering:none);s("acknowledgements")}
  if not blind and has("author-contributions"){heading([作者贡献],numbering:none);s("author-contributions")}
  if not blind and has("conflicts"){heading([利益冲突],numbering:none);s("conflicts")}
  if s("bibliography") not in (none,[]){heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}
  if has("appendix"){render-appendix(s("appendix"))}
}
