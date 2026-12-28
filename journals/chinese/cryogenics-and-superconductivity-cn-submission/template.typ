#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }).join(if english{[, ]}else{[，]})
  let addr(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u.name)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if english{en-unit(u.name).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let title-row(content,size:10.5pt,font:face,strong:false,aligning:center,above:3.2pt,below:3.2pt)=block(width:100%,above:above,below:below,{
    set par(first-line-indent:0pt,justify:aligning==left,leading:3pt,spacing:3pt)
    align(aligning,text(font:font,size:size,weight:if strong{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt,content))
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",footer-descent:22pt)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.3pt,spacing:3.3pt,justify:true)
  set footnote.entry(separator:line(length:42mm,stroke:.5pt),clearance:8pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:9pt,font:face,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.3pt,spacing:3.3pt,justify:false)
  let fn=if named{
    let corr-details=g("corresponding_details")
    let corr-auto=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")) and (not has(corr-details) or not str(corr-details).contains(a.email))).map(a=>[#a.name，E-mail：#a.email])
    let corr=(if has(corr-details){(corr-details,)}else{()})+corr-auto
    let rows=(
      if has(g("funding")){[基金项目：#g("funding")]}else{none},
      if has(g("received_date")){[收稿日期：#g("received_date")]}else{none},
      if has(g("author_bio")){[作者简介：#g("author_bio")]}else{none},
      if corr.len()>0{[通信作者：#corr.join([；])]}else{none}
    ).filter(has)
    if rows.len()>0{footnote(numbering:n=>"*",rows.join(linebreak()))}
  }
  title-row([#meta.title#fn],size:22pt,font:sans,strong:true,above:0pt,below:8pt)
  if aa.len()>0{title-row(names(),size:12pt,font:(..zh-fangsong,..latin-serif).dedup())}
  if units.len()>0{title-row([（#addr()）])}
  if has(s("abstract")){title-row([#text(font:sans,weight:"bold")[摘　要：]#s("abstract")],size:9pt,aligning:left)}
  if meta.keywords_list.len()>0{title-row([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,aligning:left)}
  if has(g("classification")) or has(g("document_code")){
    title-row([#if has(g("classification")){[中图分类号：#g("classification")]}#if has(g("document_code")){[　　文献标志码：#g("document_code")]}],size:9pt,aligning:left)
  }
  if has(g("title_en")){title-row(g("title_en"),size:10.5pt,font:sans,strong:true,above:6pt)}
  if aa.any(a=>has(a.at("name_en",default:""))){title-row(names(english:true),font:latin-serif)}
  if units.any(u=>en-unit(u.name)!=none){title-row([(#addr(english:true))],font:latin-serif)}
  if has(s("abstract-en")){title-row([#text(font:sans,weight:"bold")[Abstract: ]#s("abstract-en")],size:9pt,aligning:left)}
  if meta.keywords_en_list.len()>0{title-row([#text(font:sans,weight:"bold")[Key words: ]#meta.keywords_en_list.join("; ")],size:9pt,aligning:left)}
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else if n.pos().len()<=3{numbering("1.1",..n.pos())}else{[]})
  show heading:h=>block(width:100%,sticky:true,above:if h.level==1{13.8pt}else{3.3pt},below:3.3pt,{
    set par(first-line-indent:0pt,leading:3.3pt,spacing:3.3pt)
    text(h,size:if h.level==1{14pt}else{10.5pt},font:if h.level==2{sans}else{face},weight:if h.level==2{"bold"}else{"regular"})
  })
  set figure(gap:5pt,placement:none)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set par(first-line-indent:0pt,leading:2.8pt,spacing:2.8pt)
    text(c,size:9pt,font:if c.kind==table{sans}else{face},weight:if c.kind==table{"bold"}else{"regular"})
  }))
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none {f}
    else{
      let tail=if bits.len()>1{bits.slice(1).join()}else{[]}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Fig. #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:9pt,[注：#x.body.body]))};tail}
      block(width:100%,above:10pt,below:10pt,align(center,{
        bits.first();v(5pt);f.caption;text(size:9pt,translation);note
}))
    }
  }
  set table(stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.5pt}),align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:9pt)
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
        block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption;align(center,text(font:sans,weight:"bold",size:9pt,translation))})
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
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:9pt,leading:3.3pt,entry-spacing:3.3pt)
  }
}
