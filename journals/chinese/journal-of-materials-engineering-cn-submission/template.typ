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
  let names(english:false)=aa.filter(a=>not english or has(a.at("name_en",default:""))).map(a=>{
    let n=if english{a.name_en}else{a.name}
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#n#if ids.len()>0 or a.at("corresponding",default:false){super([#if ids.len()>0{ids.join(",")}#if a.at("corresponding",default:false){text("*")}])}]
  }).join(if english{[, ]}else{[，]})
  let addr(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u.name)!=none).map(((i,u))=>[
    #[#(i+1) ]
    #if english{en-unit(u.name).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let title-row(content,size:10.5pt,font:face,strong:false,aligning:center,above:3.2pt,below:3.2pt)=block(width:100%,above:above,below:below,{
    set par(first-line-indent:0pt,justify:aligning==left,leading:5.05pt,spacing:5.05pt)
    align(aligning,text(font:font,size:size,weight:if strong{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt,content))
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:42.55pt,top:70.9pt,bottom:56.7pt),
    header:align(center,{
      set text(font:face,size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      [材料工程];linebreak()
      [Journal of Materials Engineering];v(2pt)
      line(length:100%,stroke:.6pt)
    }),header-ascent:10pt,numbering:none,footer:none)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.05pt,spacing:5.05pt,justify:true)
  set footnote.entry(separator:line(length:42mm,stroke:.5pt),clearance:8pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:9pt,font:face,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  title-row(meta.title,size:22pt,font:sans,strong:false,above:20pt,below:18pt)
  if aa.len()>0{title-row(names(),size:10.5pt,font:face)}
  if units.len()>0{title-row([（#addr()）])}
  if has(s("abstract")){title-row([#text(font:sans,weight:"bold")[摘要：]#s("abstract")],size:10.5pt,aligning:left)}
  if meta.keywords_list.len()>0{title-row([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:10.5pt,aligning:left)}
  if has(g("doi")){title-row([doi：#g("doi")],aligning:left)}
  if has(g("classification")) or has(g("document_code")) or has(g("article_number")){
    title-row([#if has(g("classification")){[中图分类号：#g("classification")]}#if has(g("document_code")){[　　文献标识码：#g("document_code")]}#if has(g("article_number")){[　　文章编号：#g("article_number")]}],size:10.5pt,aligning:left)
  }
  if has(g("title_en")){title-row(g("title_en"),size:14pt,font:latin-serif,strong:false,above:7.75pt,below:7.75pt)}
  if aa.any(a=>has(a.at("name_en",default:""))){title-row(names(english:true),font:latin-serif)}
  if units.any(u=>en-unit(u.name)!=none){title-row([(#addr(english:true))],font:latin-serif)}
  if has(s("abstract-en")){title-row([#text(font:latin-serif,weight:"bold")[Abstract: ]#s("abstract-en")],size:10.5pt,aligning:left)}
  if meta.keywords_en_list.len()>0{title-row([#text(font:latin-serif,weight:"bold")[Key words: ]#meta.keywords_en_list.join("; ")],size:10.5pt,aligning:left)}
  let body=s("body")
  let first-head=body.fields().at("children",default:(body,)).find(x=>x.func()==heading)
  let intro=first-head!=none and first-head.fields().at("depth",default:1)==1 and first-head.body in ([引言],[前言])
  set heading(numbering:(..n)=>{
    let ns=n.pos()
    if intro{ns.at(0)=ns.first()-1}
    if ns.len()<=3 and ns.first()>0{numbering("1.1",..ns)}else{[]}
  })
  show heading:h=>if intro and h.level==1 and h.body==first-head.body{[]}
  else{block(width:100%,sticky:true,above:if h.level==1{12.8pt}else{5.05pt},below:if h.level==1{12.8pt}else{5.05pt},{
    set par(first-line-indent:0pt,leading:5.05pt,spacing:5.05pt)
    text(h,size:if h.level==1{12pt}else{10.5pt},font:if h.level<=2{sans}else{face},weight:if h.level==1{"bold"}else{"regular"})
  })}
  set figure(gap:5pt,placement:none)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set par(first-line-indent:0pt,leading:2.8pt,spacing:2.8pt)
    text(c,size:10.5pt,font:face,weight:"regular")
  }))
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none {f}
    else{
      let tail=if bits.len()>1{bits.slice(1).join()}else{[]}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Fig.#no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:9pt,[注：#x.body.body]))};tail}
      block(width:100%,above:10pt,below:10pt,breakable:block.breakable,align(center,{
        bits.first();v(5pt);f.caption;text(size:10.5pt,translation);note
      }))
    }
  }
  set table(stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.5pt}),align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:10.5pt)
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
      block(width:100%,above:10pt,below:10pt,breakable:true,{
        block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption;align(center,text(font:face,size:10.5pt,translation))})
        {show block:set block(breakable:true);t}
        note
      })
    }
  }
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
  if named and has(s("acknowledgements")){title-row([致谢：#s("acknowledgements")],aligning:left)}
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:20.6pt,below:12pt,align(center,text(font:sans,size:9pt)[参考文献]))
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    if slots.at("bib_entries",default:()).len()>0 and tr.len()>0 {
      let items=slots.bib_entries.map(e=>{
        let v=tr.find(x=>x.first()==e.key)
        if e.lang=="zh" and v!=none{e.insert("body",[#e.body#linebreak()#text(v.last(),font:latin-serif)])}
        e
      })
      set text(size:9pt)
      render-bib(slots.at("bib_manual", default: none),size:9pt,leading:6.55pt,entry-spacing:6.55pt)
      oni-bib-default(entries:items,leading:6.55pt,entry-spacing:6.55pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:6.55pt,entry-spacing:6.55pt)}
  }
  if named{
    let corr-details=g("corresponding_details")
    let corr-auto=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")) and (not has(corr-details) or not str(corr-details).contains(a.email))).map(a=>[#a.name，E-mail：#a.email])
    let corr=(if has(corr-details){(corr-details,)}else{()})+corr-auto
    let rows=(
      if has(g("funding")){[#text(font:sans)[基金项目：]#g("funding")]}else{none},
      if has(g("received_date")) or has(g("accepted_date")){[#if has(g("received_date")){[收稿日期：#g("received_date")]}#if has(g("accepted_date")){[；录用日期：#g("accepted_date")]}]}else{none},
      if corr.len()>0{[#text(font:sans)[通讯作者：]#corr.join([；])]}else{none},
      if has(g("author_bio")){[#text(font:sans)[第一作者：]#g("author_bio")]}else{none}
    ).filter(has)
    if rows.len()>0{block(width:100%,above:10pt,below:0pt,{
      set text(size:7.5pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      rows.join(linebreak())
    })}
  }
}
