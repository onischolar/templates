#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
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
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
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
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let authors=if b{()}else{meta.authors}
  let unit-list(a)=a.affiliation_list.map(u=>u.name).filter(x=>x!="")
  let uni=authors.map(unit-list).flatten().dedup()
  let registry=authors.map(a=>a.affiliation_list).flatten()
  let en-unit(u,fallback)={let a=registry.find(x=>x.name==u and x.at("name_en",default:"")!="");if a==none{fallback}else{a.name_en}}
  let latin=latin-serif
  let cn=latin+zh-serif
  let hei=latin-sans+zh-sans
  let kai=latin+zh-kai
  let fang=latin+zh-fangsong
  let row(c,n:11pt,step:13.9pt,face:cn,bold:false,indent:0pt,just:false)=block(width:100%,{
    set text(size:n,font:face,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),leading:step - n,spacing:step - n,justify:just)
    c
  })
  let split(s)=s.replace("，",",").split(regex(" *, *")).dedup().slice(0,calc.min(2,s.replace("，",",").split(regex(" *, *")).dedup().len()))
  let valid=range(1,authors.len() + 1).map(str)
  let resp=split(p("corresponding")).filter(q=>q in valid)
  let proposed=split(p("co_first")).filter(q=>q in valid)
  let first=if proposed.len()==2{proposed}else{()}
  let names-en=p("authors_en").split("\n");let units-en=p("affiliations_en").split("\n")
  let people(en:false)=authors.enumerate().map(((i,a))=>{
    let who=if en{if a.at("name_en",default:"")!=""{a.name_en}else{names-en.at(i,default:"")}}else{a.name}
    let af=unit-list(a)
    let n=if uni.len()>1{af.dedup().map(x=>str(uni.position(u=>u==x)+1)).join(",")}else{""}
    let mark=n+(if str(i + 1) in resp{"*"}else{""})+(if str(i + 1) in first{"#"}else{""})
    if who==""{[]}else{[#who#if mark!=""{super(mark)}]}
  }).filter(a=>a!=[]).join([, ])
  let places(en:false)={
    for (i,u) in uni.enumerate(){
      let a=if en{en-unit(u,units-en.at(i,default:""))}else{u}
      if a!=""{row([#if uni.len()>1{[#(i + 1)#h(.5em)]}#a],n:10pt,step:12.65pt,face:if en{latin}else{cn})}
    }
  }
  let running-title=if g("short_title")!=""{g("short_title")}else{meta.title}
  let who=if authors.len()==0{""}else{authors.first().name}
  let byline=[#if who!=""{[#who#if authors.len()>1{[ 等]} #sym.bar.v ]}#running-title]
  let head=context{
    let page-no=here().page()
    if page-no==1{
      row(byline,n:9pt,step:11.4pt)
      row([Chinese Journal of Biotechnology],n:9pt,step:11.4pt,face:latin)
    }else{
      let middle=if calc.even(page-no){[ISSN 1000-3061　CN 11-1998/Q　生物工程学报　Chin J Biotech]}else{byline}
      grid(columns:(22pt,1fr),gutter:4pt,row(str(page-no),n:9pt,step:11.4pt,face:latin),row(middle,n:9pt,step:11.4pt))
    }
  }
  let footerline=context{
    let n=here().page()
    if n>1{
      align(right,text(if calc.even(n){"http://journals.im.ac.cn/cjbcn"}else{"☏：010-64807509　cjb@im.ac.cn"},size:9pt,font:cn))
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:612.35pt,height:810.8pt,margin:(left:65.2pt,right:65.2pt,top:99.25pt,bottom:76.55pt),header:head,header-ascent:20pt,footer:footerline,footer-descent:12pt)
  set text(font:cn,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:22pt,all:true),leading:2.9pt,spacing:2.9pt,justify:true)
  row(meta.title,n:22pt,step:27pt,face:hei)
  let names=people()
  if names!=none and names!=[]{v(6pt);row(names,n:14pt,step:18pt,face:fang)}
  if uni.len()>0{v(3pt);places()}
  if p("funding")!="" or p("funding_en")!="" or p("corresponding_email")!="" or first.len()==2{
    let foot={
      if first.len()==2{row([#sym.hash These authors contributed equally to this study],n:9.5pt,step:11.5pt,face:latin)}
      if p("funding")!=""{row([资助项目：#p("funding")],n:9pt,step:11.4pt)}
      if p("funding_en")!=""{row([This work was supported by #p("funding_en").],n:9pt,step:11.4pt,face:latin)}
      if p("corresponding_email")!=""{row([#sym.ast Corresponding author. E-mail: #p("corresponding_email")],n:9pt,step:11.4pt,face:latin)}
    }
    place(bottom,float:true,clearance:6pt,block(width:100%,{line(length:33%,stroke:.45pt);v(3pt);foot}))
  }
  if "abstract" in slots{v(7pt);row([#text([摘　要：],font:hei) #slots.abstract],face:kai,just:true)}
  if meta.keywords_list.len()>0{row([#text([关键词：],font:hei)#meta.keywords_list.join("；")],face:kai)}
  let en-name=people(en:true)
  if g("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(8pt)
    if g("title_en")!=""{block(sticky:true,row(g("title_en"),n:16pt,step:21pt,face:latin,bold:true))}
    if en-name!=none and en-name!=[]{v(4pt);row(en-name,n:12pt,step:16pt,face:latin,bold:true)}
    places(en:true)
    if "abstract-en" in slots{v(4pt);row([#strong[Abstract:] #slots.at("abstract-en")],n:12pt,step:15.2pt,face:latin,just:true)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],n:12pt,step:15.2pt,face:latin)}
  }
  v(5pt)
  set heading(numbering:"1.1")
  show heading:hx=>context{
    let d=hx.level
    let n=if d==1{14pt}else if d==2{12pt}else{11pt}
    let k=if hx.numbering==none or d>3{[]}else{[#strong(numbering(hx.numbering,..counter(heading).at(hx.location())))#h(.7em)]}
    let c=if d==1{hx.body}else{
      show regex("[A-Za-z][A-Za-z0-9-]*"):it=>strong(it)
      hx.body
    }
    block(sticky:true,width:100%,above:if d==1{9pt}else{6pt},below:4pt,row(k+c,n:n,step:if d==1{18pt}else{15.2pt},face:if d==1{fang}else{cn},bold:d==1))
  }
  set figure.caption(separator:h(.64em))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  let records(k)=g(k).split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
  let figs=records("figures_en");let tbls=records("tables_en")
  show figure:f=>{
    show figure.caption:c=>context{
      let n=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      let en=(if f.kind==table{tbls}else{figs}).find(x=>x.first()==n)
      let pre=if n==""{[]}else{[#c.supplement#n#h(.6em)]}
      row(pre+c.body,n:10.5pt,step:13.2pt,face:hei)
      if en!=none and en.last()!=""{
        row([#(if f.kind==table{[Table]}else{[Figure]}) #n#h(.65em)#en.last()],n:10.5pt,step:13.2pt,face:latin)
      }
    }
    f
  }
  show table:set table(align:left+top)
  show table:set text(size:9pt,font:cn)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9pt,font:cn)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
  show regex("[!-~]{48,}"):it=>it.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  slots.body
  let declaration(label,c)={
    v(9pt);block(sticky:true,row(label,n:16pt,step:20pt,face:fang,bold:true));v(4pt)
    c
  }
  if not b and "acknowledgements" in slots{declaration([致谢],slots.acknowledgements)}
  if p("contributions")!=""{declaration([作者贡献声明],row(p("contributions"),indent:22pt,just:true))}
  if p("conflict")!=""{declaration([作者利益冲突公开声明],row(p("conflict"),indent:22pt,just:true))}
  let bib=slots.at("bib_entries",default:())
  let pairs=records("reference_translation")
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    v(8pt);block(sticky:true,row([REFERENCES],n:11pt,step:13.2pt,face:latin,bold:true));v(4pt)
    set text(size:9pt)
    {render-bib(slots.at("bib_manual", default: none),leading:3.2pt,entry-spacing:3.2pt);if bib.len()>0{oni-bib-default(entries:bib.map(e=>{
      let x=pairs.find(q=>q.first()==e.key)
      if e.lang=="zh" and x!=none and x.last()!=""{
        e.insert("body",[#e.body#linebreak()#text(x.last(),font:latin)])
      }
      e
    }),leading:1pt,entry-spacing:1pt)}}
  }
  if "appendix" in slots{render-appendix(slots.appendix)}
}
