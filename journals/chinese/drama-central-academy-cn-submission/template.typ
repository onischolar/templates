#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let name-row=aa.map(a=>a.name).join(h(.8em))
  let detail=aa.map(a=>{
    let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
    if units.len()>0{[#a.name，#units.join("、")]}else{a.name}
  }).join([；])
  let mail=if has(g("contact_email")){g("contact_email")}else{aa.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")}
  let infos=(
    if has(detail){detail}else{none},
    if named and has(g("author_bio")){g("author_bio")}else{none},
    if named and has(g("postal_address")){[通讯地址：#g("postal_address")]}else{none},
    if named and has(g("postcode")){[邮编：#g("postcode")]}else{none},
    if named and has(g("contact_phone")){[电话：#g("contact_phone")]}else{none},
    if has(mail){[电子邮箱：#mail]}else{none}
  ).filter(has)
  let hasbio=infos.len()>0
  let fund=if named{g("funding")}else{""}
  let hasfund=has(fund)
  let row(c,fs:10.5pt,font:face,weight:"regular",pos:left,above:5.5pt,below:5.5pt,pitch:16pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:pos==left,leading:calc.max(2pt,pitch - fs),spacing:5.5pt)
    align(pos,c)
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(width:185mm,height:260mm,margin:(x:30mm,top:34mm,bottom:21mm),numbering:"1",number-align:center+bottom,footer-descent:16pt)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:21.5pt,justify:true)
  set footnote.entry(separator:line(length:80pt,stroke:.5pt),gap:5pt,clearance:10pt,indent:0pt)
  show footnote.entry:set text(size:9pt,font:face,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
  show footnote.entry:it=>{show super:s=>s.body;it}
  row([#meta.title#if hasfund{if hasbio{super[①]}else{footnote(fund)}}],fs:20pt,font:sans,weight:"bold",pos:center,above:20pt,below:17pt,pitch:27pt)
  if hasbio{
    row([#name-row#footnote(numbering:_=>"*",{
      infos.join([；]);if hasfund{linebreak();[① #fund]}
    })],pos:right,above:0pt,below:10pt)
  }else if aa.len()>0{row(name-row,pos:right,above:0pt,below:10pt)}
  if has(s("abstract")){row([#text(font:sans,weight:"bold")[内容提要：]#s("abstract")],fs:9pt,pitch:14pt)}
  if meta.keywords_list.len()>0{row([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("　")],fs:9pt,pitch:14pt)}
  if has(g("classification")) or has(g("document_code")) or has(g("article_number")){
    row([#if has(g("classification")){[中图分类号：#g("classification")]}#if has(g("document_code")){[　文章标识码：#g("document_code")]}#if has(g("article_number")){[　文章编号：#g("article_number")]}],fs:9pt,pitch:14pt)
  }
  if has(g("doi")){row([DOI:#g("doi")],fs:9pt,font:latin-serif,pitch:14pt)}
  if has(g("title_en")){row(g("title_en"),fs:11pt,font:latin-serif,weight:"bold",pos:center,pitch:16pt)}
  if has(s("abstract-en")){row([#text(weight:"bold")[Abstract: ]#s("abstract-en")],fs:9pt,font:latin-serif,pitch:14pt)}
  if meta.keywords_en_list.len()>0{row([#text(weight:"bold")[Keywords: ]#meta.keywords_en_list.join(", ")],fs:9pt,font:latin-serif,pitch:14pt)}
  let body=s("body")
  let first-head=body.fields().at("children",default:(body,)).find(x=>x.func()==heading)
  let intro=first-head!=none and first-head.fields().at("depth",default:1)==1 and first-head.body in ([引言],[绪论],[前言])
  let hnum(..n)={let a=n.pos();let i=a.last()
    if a.len()==1{if intro and i==1{[]}else{[#numbering("一",if intro{i - 1}else{i})、]}}else if a.len()==2{[（#numbering("一",i)）]}else if a.len()==3{[#i. ]}else{[（#i）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context{
    let n=if h.numbering==none or h.body in ([结语],[引言],[结论]){[]}else{if h.supplement==[附录]{[#numbering(h.numbering, ..counter(heading).at(h.location())) ]}else{hnum(..counter(heading).at(h.location()))}}
    block(width:100%,sticky:true,above:if h.level==1{21.5pt}else{5.5pt},below:if h.level==1{21.5pt}else{5.5pt},{
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
      align(if h.level==1{center}else{left},text([#n#h.body],font:face,weight:"bold",size:if h.level==1{12pt}else{10.5pt}))
    })
  }
  set figure(gap:5.5pt,placement:none)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    text(c,size:9pt)
  }))
  set table(stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.5pt}),align:left+top,inset:(x:2pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.8pt),t))
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=bits.slice(1).join()
      let tr={show block:x=>if x.body.func()!=align{x.body};tail}
      let note={show block:x=>if x.body.func()==align{align(left,x.body.body)};tail}
      block(width:100%,above:10pt,below:10pt,breakable:true,{
        block(width:100%,sticky:true,below:5.5pt,{f.caption;align(center,tr)})
        {show block:set block(breakable:true);t}
        note
      })
    }
  }
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:16pt,below:10pt,text(size:12pt,weight:"bold")[参考文献：])
    let corrections=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let entries=slots.at("bib_entries",default:()).map(e=>{
      let v=corrections.find(x=>x.first()==e.key)
      if v!=none{e.insert("body",text(v.last()))}
      e
    })
    set text(size:9pt,top-edge:9pt)
    render-bib(slots.at("bib_manual", default: none),size:9pt,leading:7pt,entry-spacing:7pt)
    if entries.len()>0{oni-bib-default(entries:entries,mode:"grid",leading:7pt,entry-spacing:7pt)}
  }
}
