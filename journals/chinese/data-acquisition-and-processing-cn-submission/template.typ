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
    let gap=3.5pt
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
          align(center,frame([#if listed.len()>1{[#(i+1). ]}#line],s:9pt,lang:if en{"en"}else{"zh"},face:if en{latin-serif}else{serif}))
        }
      }
    }
  }
  let s(k)=slots.at(k,default:[])
  let note=true in (has("funding"),has("author-bios"),g("author_note")!="",g("corresponding_note")!="")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,y:24mm),numbering:none)
  set text(font:serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:22pt,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let fs=if it.level==1{14pt}else{11pt}
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    block(sticky:true,above:if it.level==1{11pt}else{7pt},below:4.5pt,text(font:sans,size:fs,top-edge:fs,weight:"bold",[
      #if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.72em)]}#it.body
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
  set table(stroke:.45pt,inset:4pt)
  show footnote.entry:set par(first-line-indent:0pt)
  align(center,frame(text(font:sans,weight:"bold",meta.title),s:19pt,lang:"en"))
  v(7pt);group()
  if not blind and note{
    v(9pt)
    block({
      set text(font:serif,size:9pt)
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
      if g("author_note")!=""{[#strong[第一作者：]#g("author_note")];parbreak()}
      if g("corresponding_note")!=""{[#strong[通信作者：]#g("corresponding_note")];parbreak()}
      if has("funding"){[#strong[基金项目：]#s("funding")];parbreak()}
      if has("author-bios"){s("author-bios")}
    })
  }
  v(8pt)
  if has("abstract"){frame([#strong[摘要：]#s("abstract")],s:10.5pt)}
  if meta.keywords_list.len()>0{frame([#strong[关键词：]#meta.keywords_list.join("；")],s:10.5pt)}
  if g("title_en")!="" or has("abstract-en"){
    v(10pt)
    if g("title_en")!=""{align(center,frame(text(weight:"bold",g("title_en")),s:15pt,lang:"en"))}
    group(en:true)
    v(7pt)
    if has("abstract-en"){frame([#strong[Abstract: ]#s("abstract-en")],s:10.5pt,lang:"en")}
    if meta.keywords_en_list.len()>0{frame([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],s:10.5pt,lang:"en")}
  }
  if has("highlights"){
    v(8pt)
    block(sticky:true,below:3pt,text(font:sans,weight:"bold",[Highlights]))
    frame(s("highlights"),s:10.5pt,lang:"en")
  }
  v(8pt)
  slots.body
  if not blind and has("acknowledgements"){heading([致谢],numbering:none);s("acknowledgements")}
  if s("bibliography") not in (none,[]){heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has("appendix"){ render-appendix(s("appendix")) }
}
