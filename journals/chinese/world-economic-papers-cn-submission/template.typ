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
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all-units.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>a.at(if en{"name_en"}else{"name"},default:""))
    .filter(ok).join(if en{", "}else{"　"})
  let addresses(en:false)=units.filter(u=>not en or translated(u)!=none).map(u=>{
    let people=authors.filter(a=>u in a.affiliation_list.map(it=>it.name))
      .map(a=>a.at(if en{"name_en"}else{"name"},default:"")).filter(ok)
    [#if en{translated(u).name_en}else{u}#if units.len()>1 and people.len()>0{[(#people.join(if en{", "}else{"、"}))]}]
  }).join(if en{"; "}else{"；"})
  let row(c,size:8.8pt,pitch:14.2pt,font:zh-fangsong,weight:"regular",pos:left,above:0pt,below:0pt,indent:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:indent,leading:calc.max(1pt,pitch - size),spacing:calc.max(1pt,pitch - size),justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:185mm,height:260mm,margin:(x:23.5mm,top:33mm,bottom:23mm),
    header:context{
      let n=counter(page).get().first()
      set text(font:zh-fangsong,size:10.3pt)
      if n==1{
        align(center,text(font:zh-kai,size:10pt,weight:"bold")[世界经济文汇])
        align(center,text(font:latin-serif,size:9pt,style:"italic")[World Economic Papers])
        line(length:100%,stroke:.4pt)
        v(-2pt)
        line(length:100%,stroke:.4pt)
      }else{
        grid(columns:(auto,1fr,auto),align:left,
          if calc.even(n){[ #n]}else{[]},
          align(center,[世界经济文汇]),
          if calc.odd(n){[#n]}else{[]})
        line(length:100%,stroke:.5pt)
      }
    })
  let size=10.3pt
  let pitch=15.73pt
  let lead=pitch - size
  set text(font:zh-fangsong,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let foot=counter(footnote)
  let star(_)=text("*")
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:3pt,clearance:11pt)
  show footnote.entry:set text(font:zh-fangsong,size:7.8pt,top-edge:7.8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  let byline-note={
    if not blind{
      if ok(addresses()){[作者单位：#addresses()。 ]}
      if ok(g("bio")){[第一作者简介：#g("bio")。 ]}
      if ok(g("contact")){[联系人：#g("contact")。 ]}
      else{
        let es=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
        if ok(es){[作者邮箱：#es。 ]}
      }
      if ok(g("funding")){[基金项目：#g("funding")。]}
    }
  }
  row(meta.title,size:17pt,pitch:24pt,font:zh-fangsong,pos:center,above:28pt,below:2pt,sticky:true)
  if ok(g("subtitle")){row([——#g("subtitle")],size:13.7pt,pitch:20pt,font:zh-kai,pos:center,below:13pt,sticky:true)}
  row([#names()#if ok(byline-note){footnote(numbering:star,byline-note)}],size:11.8pt,pitch:18pt,font:zh-kai,pos:center,above:10pt,below:13pt)
  if ok(s("abstract")){pad(left:17pt,right:17pt,row([#text(font:zh-strong)[摘 要]#h(1em)#s("abstract")],indent:2em))}
  if meta.keywords_list.len()>0{
    pad(left:17pt,right:17pt,row([#text(font:zh-strong)[关键词]#h(1em)#meta.keywords_list.join("　")],indent:2em))
  }
  if ok(g("jel")){pad(left:17pt,right:17pt,row([JEL分类号：#g("jel")],indent:2em))}
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    if nums.len()==1{numbering("一、",nums.last())}
    else if nums.len()==2{numbering("（一）",nums.last())}
    else if nums.len()==3{numbering("1.",nums.last())}
    else{numbering("（1）",nums.last())}
  })
  show heading:set text(font:zh-kai,size:11.8pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(size:13.7pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:24pt,below:16pt)
  show heading.where(level:2):it=>pad(left:2em,it)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-fangsong,size:10.3pt)
  show heading.where(level:3):it=>pad(left:2em,it)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-fangsong,size:8.8pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(font:zh-fangsong,size:7.8pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:end)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){render-appendix(s("appendix"))}
  if not blind and ok(s("acknowledgements")){row([致谢：#s("acknowledgements")],above:6pt)}
  let entries=slots.at("bib_entries",default:()).sorted(key:e=>e.order)
  let manual=slots.at("bib_manual",default:none)
  if entries.len()>0 or ok(manual){
    row([参 考 文 献],size:13.7pt,pitch:20pt,font:zh-kai,pos:center,above:16pt,below:8pt,sticky:true)
    {
      set text(font:zh-fangsong,size:7.8pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      if ok(manual){manual}
      if slots.at("bib_entries",default:()).any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:4pt)
      }else{
        let ordered=entries.filter(e=>e.lang!="zh")+entries.filter(e=>e.lang=="zh")
        oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:4pt)
      }
    }
  }
  row(g("title_en"),size:12pt,pitch:17pt,font:latin-serif,weight:"bold",pos:center,above:15pt,below:5pt,sticky:true)
  row(names(en:true),size:10pt,pitch:15pt,font:latin-serif,pos:center,sticky:true)
  row(addresses(en:true),size:9pt,pitch:13.5pt,font:latin-serif,pos:center,below:5pt)
  if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:9pt,pitch:14.2pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],size:9pt,pitch:14.2pt,font:latin-serif)}
  if not blind and ok(g("funding_en")){row([Funding: #g("funding_en")],size:9pt,pitch:14.2pt,font:latin-serif)}
}
