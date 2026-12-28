
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let records=meta.at("affiliations",default:())
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let units=authors.map(units-of).flatten().dedup()
  let cn=latin-serif+zh-serif
  let sans=zh-strong
  let kai=zh-kai
  let fang=zh-fangsong
  let paper=(paper:"a4",margin:(left:42.55pt,right:42.55pt,top:65.2pt,bottom:48.2pt))
  let run-head=context{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    set text(font:cn,size:9pt,top-edge:1em,bottom-edge:0pt)
    let vol=g("volume")
    let issue=g("issue")
    let y=g("issue_year")
    let m=g("issue_month")
    let n=counter(page).display("1")
    let year=if y!=""{[#y 年]}else{[]}
    let no=if issue!=""{[第 #issue 期]}else{[]}
    if here().page()==1{
      grid(columns:(1fr,3.5fr,1fr),align:(left,center,right),row-gutter:2pt,
        [#if vol!=""{[第 #vol 卷 ]}#no],text(font:sans,size:14pt)[农　业　工　程　学　报],
        [#if vol!=""{[Vol. #vol ]}#if issue!=""{[No. #issue]}],
        [#year#if m!=""{[ #m 月]}],text(font:latin-serif)[Transactions of the Chinese Society of Agricultural Engineering],
        [#g("issue_date_en")#h(.6em)#n])
    }else if calc.even(here().page()){
      grid(columns:(1fr,3.5fr,1fr),align:(left,center,right),n,[农业工程学报（http://www.tcsae.org）],year)
    }else{
      let a=authors.at(0,default:none)
      let name=if a==none{[]}else{[#a.name#if authors.len()>1{[等]}：]}
      let run=if g("short_title")==""{meta.title}else{g("short_title")}
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),no,
        if blind{[农业工程学报]}else if run==[]{[农业工程学报]}else{[#name#run]},n)
    }
  }
  let p(x,n:10.5pt,f:cn,w:"regular",a:left,l:3pt,keep:false)=block(width:100%,sticky:keep,{
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:l,spacing:l,justify:a==left)
    align(a,x)
  })
  let mid(x,n:10.5pt,f:cn,w:"regular")=p(x,n:n,f:f,w:w,a:center)
  let b(x)=text(font:sans,weight:"bold",x)
  let references(entries,gap)={
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
    for e in entries{
      block(width:100%,breakable:true,below:gap,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  let en-unit(u)={
    let reg=records.find(x=>not repr(x).starts-with("\"") and x.name==u and x.at("name_en",default:"")!="")
    let au=authors.map(a=>a.at("affiliation_list",default:()).filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).find(x=>x!="")).find(x=>x not in (none,""))
    if reg!=none{reg.name_en}else if au!=none{au}else{""}
  }
  let person-data(en:false)={
    let names=authors.map(a=>{
      let n=if en{a.at("name_en",default:"")}else{a.name}
      let i=if units.len()>1{units-of(a).map(u=>str(units.position(x=>x==u)+1)).join(",")}else{""}
      let marker=i+(if a.at("corresponding",default:false){"※"}else{""})
      if n==""{[]}else{[#n#if marker!=""{super(marker)}]}
    }).filter(x=>x!=[])
    if names.len()>0{mid(names.join(if en{[, ]}else{[，]}),n:if en{10.5pt}else{14pt},f:if en{latin-sans}else{fang});v(4pt)}
    let work=units.enumerate().map(((i,u))=>{
      let x=if en{en-unit(u)}else{u}
      if x==""{[]}else{[#if units.len()>1{[#(i+1). ]}#x]}
    }).filter(x=>x!=[])
    if work.len()>0{mid([（#if en{emph(work.join([; ]))}else{work.join([；])}）],n:9pt,f:if en{latin-serif}else{cn})}
  }
  let people=authors.filter(a=>a.at("corresponding",default:false))
  let contact(en:false)={
    let valid=people.map(a=>{
    let n=if en{a.at("name_en",default:"")}else{a.name}
    let extra=if en{""}else{g("contact_credentials")}
    if n==""{[]}else{[#n#if extra!=""{[，#extra]}#if g("contact_phone")!=""{if en{[; Tel: #g("contact_phone")]}else{[；电话：#g("contact_phone")]}}#if a.at("email",default:"")!=""{[#if en{[; E-mail: ]}else{[；E-mail：]}#link("mailto:"+a.email,a.email)]}]}
    }).filter(x=>x!=[])
    if valid.len()==0{[]}else{valid.join(if en{[; ]}else{[；]})}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..paper,columns:2,header:run-head,header-ascent:4mm,footer:none,numbering:none)
  set columns(gutter:21.25pt)
  set text(font:cn,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:20pt,all:true),justify:true,leading:3.2pt,spacing:3.2pt)
  show regex("[!-~]{65,}"):x=>x.text.clusters().chunks(15).map(z=>z.join("")).join(sym.zws)
  let front={
  v(30pt);mid(meta.title,n:18pt,f:sans,w:"bold");v(12pt)
  if authors.len()>0{v(8pt);person-data()}
  if s("abstract")!=[]{v(7pt);p([#b[摘　要：]#s("abstract")],n:9pt,l:4.2pt)}
  if meta.keywords_list.len()>0{p([#b[关键词：]#text(font:kai,meta.keywords_list.join("；"))],n:9pt,l:4.2pt)}
  if g("doi")!=""{p([doi：#link("https://doi.org/"+g("doi"),g("doi"))],n:9pt,l:4.2pt)}
  let tags=(("clc","中图分类号："),("doc_code","文献标志码："),("article_number","文章编号：")).filter(x=>g(x.first())!="")
  if tags.len()>0{p(tags.map(x=>[#b(x.last())#g(x.first())]).join([　　]),n:9pt,l:4.2pt)}
  }
  let note-block={
  if not blind{
    let notes=(
      ("received","收稿日期："),("revised","修订日期："),("funding","基金项目："),("biography","作者简介："),("member","中国农业工程学会会员："),
    ).filter(x=>g(x.first())!="")
    if notes.len()>0 or contact()!=[]{
      block(width:100%,{
        line(length:40mm,stroke:.4pt);v(3pt)
        for x in notes{p([#x.last()#g(x.first())],n:7.5pt,l:3.5pt)}
        if contact()!=[]{p([※通信作者。#contact()],n:7.5pt,l:3.5pt)}
      })
    }
  }
  }
  let cite-panel={
  if not blind{
    if g("publication_citation")!=""{v(6pt);p(g("publication_citation"),n:9pt,f:sans)}
    if g("publication_citation_en")!=""{p(g("publication_citation_en"),n:9pt,f:latin-serif)}
  }
  }
  context{
    let contents=block(width:100%,{front;cite-panel;v(12pt)})
    if measure(contents,width:510.17pt).height>490pt{set page(columns:1);contents}
    else{place(top,scope:"parent",float:true,contents)}
    if note-block!=[]{place(bottom,scope:"parent",float:true,clearance:4pt,note-block)}
  }
  let numbered(..ns)={
    let q=ns.pos()
    let first=q.first()
    let i=if g("omit_introduction")==true{first}else{first - 1}
    (str(i),..q.slice(1).map(str)).join(".")
  }
  set heading(numbering:numbered)
  show heading:hd=>context{
    let i=hd.level
    let number=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    let label=[#if number!=[]{[#number#h(.7em)]}#hd.body]
    block(width:100%,sticky:true,above:if i==1{6pt}else{3.2pt},below:if i==1{6pt}else{3.2pt},
      p(label,n:if i==1{11pt}else{10pt},f:if i < 3{sans}else{kai},w:if i < 3{"bold"}else{"regular"}))
  }
  set math.equation(supplement:[式],numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(sticky:true,above:6pt,below:6pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt,font:sans)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):z=>{
      let lead=z.body.at("children",default:(z.body,)).first().at("text",default:"")
      if f.caption==none or z.body.func()==align or lead.starts-with("("){z}else{context mid([Fig. #f.caption.counter.display(f.numbering)#h(.6em)#z.body],n:9pt,f:latin-serif);parbreak()}
    }
    f
    if f.scope=="parent"{place.flush()}
  }
  let table-styling(t,head,english:[],is-english:false)=table(columns:t.columns,
    table.header(..(if is-english{(table.cell(colspan:head.children.len(),inset:0pt,english),)}else{()}),
      table.hline(stroke:.75pt),..head.children,table.hline(stroke:.5pt)),
    ..t.children.slice(1),table.hline(stroke:.75pt))
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:3pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.where(kind:table):f=>{
    let ch=f.body.at("children",default:())
    let bil=f.caption!=none and ch.len()==2 and ch.first().func()==table
    show block.where(above:.35em):z=>if not bil or z.body.func()==align{z}
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd==none or hd.func()!=table.header or t.children.any(x=>x.func()==table.hline){t}else{
        let en=if not bil{[]}else{context if here().page()==f.location().page(){
          show block.where(above:.35em):z=>if z.body.func()!=align{context mid([Table #f.caption.counter.display(f.numbering)#h(.5em)#z.body],n:9pt,f:latin-serif)}
          ch.last()
        }}
        table-styling(t,hd,english:en,is-english:bil)
      }
    }
    f
    if f.scope=="parent"{place.flush()}
  }
  show raw.where(block:true):oni-raw-block
    slots.body
    if not blind and s("acknowledgements")!=[]{v(6pt);p([致谢],n:10pt,f:sans,keep:true);s("acknowledgements")}
    if slots.bibliography not in (none,[],[ ]){
      v(6pt);p([\[参　考　文　献\]],n:9pt,f:sans,w:"bold",a:center,keep:true)
      set text(size:9pt)
      {
        slots.at("bib_manual", default: none)
        if slots.bib_entries.len()>0 {
          references(slots.bib_entries,3pt)
        }
      }
    }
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
  let en=g("title_en")
  if en!="" or s("abstract-en")!=[] or meta.keywords_en_list.len()>0{
    let english={
    v(15pt)
    if en!=""{mid(en,n:16pt,f:latin-serif,w:"bold")}
    if authors.len()>0{v(6pt);person-data(en:true)}
    if s("abstract-en")!=[]{v(6pt);p([#strong[Abstract:] #s("abstract-en")],n:10pt,f:latin-serif)}
    if meta.keywords_en_list.len()>0{p([#strong[Keywords:] #meta.keywords_en_list.join("; ")],n:10pt,f:latin-serif)}
    }
    context{
      if measure(english,width:510.17pt).height>330pt{set page(columns:1);english}
      else{place(bottom,scope:"parent",float:true,clearance:4pt,block(width:100%,english))}
    }
  }
}
