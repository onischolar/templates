#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let units=aa.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name)).dedup(key:u=>u.name)
  let all-units=aa.map(a=>a.affiliation_list).flatten()
  let en-unit(n)=all-units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let ack=named and has(s("acknowledgements"))
  let names(english:false)=aa.filter(a=>not english or has(a.at("name_en",default:""))).map(a=>{
    let n=if english{a.name_en}else{a.name}
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#n#if (units.len()>1 and ids.len()>0) or a.at("corresponding",default:false){super([#if units.len()>1 and ids.len()>0{ids.join(",")}#if a.at("corresponding",default:false){text(if ack{"**"}else{"*"})}])}]
  }).join(if english{[, ]}else{[，]})
  let addr(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u.name)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if english{en-unit(u.name).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let fang=(..zh-fangsong,..latin-sans).dedup()
  let kai=(..zh-kai,..latin-sans).dedup()
  let title-row(content,size:10.5pt,font:face,strong:false,aligning:center,above:3.2pt,below:3.2pt)=block(width:100%,above:above,below:below,{
    set par(first-line-indent:0pt,justify:aligning==left,leading:size*.5,spacing:size*.5)
    align(aligning,text(font:font,size:size,weight:if strong{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt,content))
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:54pt,top:72pt,bottom:72pt),numbering:none)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:8pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:8pt,font:face,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  let notes=if named{
    let details=g("corresponding_details")
    let corr=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")) and (not has(details) or not str(details).contains(a.email))).map(a=>[#a.name；E-mail：#a.email])
    let contact=(if has(details){(details,)}else{()})+corr
    let rows=(
      if has(g("received_date")) or has(g("revised_date")){[#if has(g("received_date")){[收稿日期：#g("received_date")]}#if has(g("revised_date")){[　　修回日期：#g("revised_date")]}]}else{none},
      if has(g("funding")){[基金项目：#g("funding")]}else{none},
      if has(g("author_bio")){[作者简介：#g("author_bio")]}else{none},
      if ack{[\* 致谢：#s("acknowledgements")]}else{none},
      if contact.len()>0{[#text(if ack{"**"}else{"*"})责任作者：#contact.join([；])]}else{none}
    ).filter(has)
    if rows.len()>0{block(width:100%,breakable:true,{
      set text(font:face,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6.25pt,spacing:6.25pt,justify:false)
      line(length:40mm,stroke:.5pt);v(3pt);rows.join(linebreak())
    })}
  }
  title-row([#meta.title#if ack{super(text("*"))}],size:18pt,font:sans,strong:false,above:10pt,below:6pt)
  if aa.len()>0{title-row(names(),size:14pt,font:fang)}
  if units.len()>0{title-row([（#addr()）],size:7.5pt)}
  if has(s("abstract")){
    let abs={show strong:x=>if x.body in ([目的],[方法],[结果],[结论]){[\[#x.body\]]}else{x};s("abstract")}
    title-row([#text(font:sans,weight:"bold")[摘要：]#abs],size:9pt,aligning:left)
  }
  if meta.keywords_list.len()>0{title-row([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:sans,size:9pt,aligning:left)}
  if has(g("classification")) or has(g("document_code")) or has(g("article_number")){
    title-row([#if has(g("classification")){[中图分类号：#g("classification")]}#if has(g("document_code")){[　　文献标识码：#g("document_code")]}#if has(g("article_number")){[　　文章编号：#g("article_number")]}],size:9pt,aligning:left)
  }
  if named and has(g("doi")){title-row([doi：#g("doi")],size:9pt,aligning:left)}
  if has(g("title_en")){title-row(g("title_en"),size:14pt,font:latin-sans,strong:true,above:12pt,below:6pt)}
  if aa.any(a=>has(a.at("name_en",default:""))){title-row(emph(names(english:true)),font:latin-sans,size:14pt)}
  if units.any(u=>en-unit(u.name)!=none){title-row([(#addr(english:true))],font:latin-sans,size:7.5pt)}
  if has(s("abstract-en")){
    let abs={show strong:x=>if x.body in ([Objective],[Methods],[Method],[Results],[Result],[Conclusion]){[\[#x.body\]]}else{x};s("abstract-en")}
    title-row([#text(font:latin-sans,weight:"bold")[Abstract: ]#abs],font:latin-sans,size:10.5pt,aligning:left)
  }
  if meta.keywords_en_list.len()>0{title-row([#text(font:latin-sans,weight:"bold")[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-sans,size:10.5pt,aligning:left)}
  context if has(notes){
    let height=measure(notes,width:487.28pt).height
    if height<=130pt{place(bottom,float:true,clearance:8pt,notes)}else{notes}
  }
  let body=s("body")
  set heading(numbering:"1.1")
  show heading:h=>block(width:100%,sticky:true,above:if h.level==1{11pt}else{6pt},below:if h.level==1{7pt}else{5.5pt},{
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    text(h,size:if h.level==1{14pt}else{10.5pt},font:if h.level==1{fang}else if h.level==2{sans}else if h.level==3{kai}else{face},weight:"regular")
  })
  set figure(gap:5pt,placement:none)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set par(first-line-indent:0pt,leading:2.8pt,spacing:2.8pt)
    text(c,size:9pt,font:sans,weight:"regular")
  }))
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none {f}
    else{
      let tail=if bits.len()>1{bits.slice(1).join()}else{[]}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Fig. #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(center,text(size:9pt,[注：#x.body.body]))};tail}
      block(width:100%,above:10pt,below:10pt,align(center,{
        bits.first();v(5pt);note;f.caption;text(font:latin-sans,size:9pt,weight:"regular",translation)
}))
    }
  }
  set table(stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.4pt}),align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2.8pt,spacing:2.8pt)
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.8pt),t))
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Table #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:9pt,[注：#x.body.body]))};tail}
      let carry=block(width:100%,above:10pt,below:10pt,breakable:t.children.len()>9,{
        block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption;align(center,text(font:latin-sans,size:9pt,weight:"regular",translation))})
        {show block:set block(breakable:true);t}
        note
      })
      carry
    }
  }
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){
    show heading.where(level:1):h=>context {
      let first=query(heading.where(level:1)).first(default:none)
      if h.body in ([引言],[前言]) and first!=none and h.location()==first.location() { counter(heading).update(0) }else{h}
    }
    s("body")
  }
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
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:8pt,below:8pt,align(left,text(font:face,size:10.5pt,weight:"regular")[参考文献：]))
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    if slots.at("bib_entries",default:()).len()>0 and overrides.len()>0 {
      let items=slots.bib_entries.map(e=>{
        let o=overrides.find(x=>x.first()==e.key)
        if o!=none{e.insert("body",if e.label==none{[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        e
      })
      set text(size:7.5pt)
      set par(justify:false)
      render-bib(slots.at("bib_manual",default:none),size:7.5pt,leading:3.75pt,entry-spacing:3.75pt)
      oni-bib-default(entries:items,leading:3.75pt,entry-spacing:3.75pt)
    }else{render-bib(s("bibliography"),size:7.5pt,leading:3.75pt,entry-spacing:3.75pt)}
  }
}
