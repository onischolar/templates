#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=p("manuscript_language",default:"zh")=="en"
  let L(zh,en-text)=if en {en-text}else{zh}
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(a=>a.name).filter(has).dedup()
  let equivalent(u)={
    let a=entries.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if a==none {none}else{a.name_en}
  }
  let author(a,english:false)={
    let name=if english {a.name_en}else{a.name}
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#name#if units.len()>1 and ns.len()>0 {super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let name-line(english:false)=authors.filter(a=>not english or has(a.at("name_en",default:none))).map(a=>author(a,english:english)).join(if english {", "}else{"，"})
  let unit-line(english:false)=units.enumerate().filter(((i,u))=>not english or has(equivalent(u))).map(((i,u))=>[#if units.len()>1 {super(str(i+1))}#if english {equivalent(u)}else{u}]).join(if english {"; "}else{"；"})
  let title-zh=meta.title
  let title-en=p("title_en")
  let main-title=if en and has(title-en){title-en}else{title-zh}
  let category=(research:("研究论文","Original Article"),rapid:("研究快报","Rapid Report"),method:("实验方法","Experimental Method"),review:("综述","Review"),history:("科海拾贝","Physiology Matters"),discussion:("读编往来/学术争鸣","Letter to the Editor"),book:("书评","Book Review")).at(p("article_type",default:"research"),default:("研究论文","Original Article"))
  set document(title:main-title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.7mm,y:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:if en {"en"}else{"zh"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en {1em}else{2em},all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:where==left)
    align(where,c)
  })
  if not en {row([题名页],weight:"bold",where:center,sticky:true)}
  row(L(category.first(),category.last()),size:14pt,weight:"bold",sticky:true)
  row(main-title,size:16pt,weight:"bold",sticky:true)
  if named and authors.len()>0 {
    row(name-line(english:en))
    if en and has(unit-line(english:true)){row(emph(unit-line(english:true)))}
    if not en and has(unit-line()){row(unit-line())}
  }
  if named and has(p("funding")){row(p("funding"))}
  if named and has(p("funding_en")){row(p("funding_en"),font:latin-serif)}
  if named and has(p("running_title")){row([#strong(L("眉题：","Running title: "))#p("running_title")])}
  if named and has(p("equal_contributors")){row([#super("#") #p("equal_contributors")])}
  let contact=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:none)))
  if named and (has(p("correspondence")) or contact.len()>0){
    row([#super("*") #strong(L("通讯作者：","Corresponding author: "))#p("correspondence") #contact.map(a=>a.email).join("; ")])
  }
  if named and has(p("contact_address")){row([#strong(L("通讯地址：","Correspondence address: "))#p("contact_address")])}
  context {
    let fig-count=counter(figure.where(kind:image)).final().first()
    let tab-count=counter(figure.where(kind:table)).final().first()
    let pages=counter(page).final().first()
    row([#L("总页数：","Pages: ")#pages　#L("图数：","Figures: ")#fig-count　#L("表数：","Tables: ")#tab-count#if has(p("word_count")){[　#L("字数：","Words: ")#p("word_count")]}])
  }
  if has(p("ai_disclosure")){
    row(strong(L("AIGC 使用声明","Declaration on the Use of AIGC Tools")),where:center,sticky:true)
    row(p("ai_disclosure"))
  }
  let abstract-page(english:false)={
    let title=if english {title-en}else{title-zh}
    let abstract=s(if english {"abstract-en"}else{"abstract"})
    let kws=if english {meta.keywords_en_list}else{meta.keywords_list}
    if has(abstract) or kws.len()>0 or (english and has(title)) {
      pagebreak(weak:true)
      if has(title) {row(title,size:16pt,weight:"bold",font:if english {latin-serif}else{zh-serif},sticky:true)}
      let n=name-line(english:english)
      if has(n){row(n)}
      let u=unit-line(english:english)
      if has(u){row(if english {emph(u)}else{u})}
      if has(abstract){row([#strong(if english {"Abstract: "}else{"摘 要："})#abstract],font:if english {latin-serif}else{zh-serif})}
      if kws.len()>0 {row([#strong(if english {"Key words: "}else{"关键词："})#kws.join(if english {"; "}else{"；"})])}
      if not english and has(p("clc")){row([中图分类号：#p("clc")])}
    }
  }
  if en {abstract-page(english:true);abstract-page()}else{abstract-page();abstract-page(english:true)}
  set heading(numbering:"1.1.1",supplement:[#L("节","Section")])
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set par(first-line-indent:0pt,justify:false) if not en
  show heading:set par(first-line-indent:0pt,justify:false) if en
  show heading.where(level:1).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(sticky:true,above:6pt,below:6pt) if not en
  show heading:set block(sticky:true,above:6pt,below:6pt) if en
  set math.equation(numbering:"(1)",supplement:[#L("式","Equation")])
  show figure.where(kind:image):set figure(supplement:[#L("图","Fig.")])
  show figure.where(kind:table):set figure(supplement:[#L("表","Table")])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.caption:set align(left)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(font:latin-serif,size:12pt)
  show table:set par(first-line-indent:0pt,leading:8.7pt,justify:false)
  if has(s("body")) {
    if en {s("body")}
    else {
      show heading.where(level:2): it => strong[#counter(heading).display(it.numbering) #it.body　]
      oni-run-in-headings(s("body"),levels:(2,))
    }
  }
  if named and has(s("acknowledgements")) {
    row([#strong(L("致谢：","ACKNOWLEDGEMENTS: "))#s("acknowledgements")])
  }
  let render-appendix(doc, bare:none, transform:x=>x) = context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { (if en{"Appendix "}else{"附录 "}) + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:if en{[Section]}else{[节]})
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:if en{[Equation]}else{[式]})
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none,if en{[Appendix]}else{[附录]})}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  }
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering:none)[#L("附录","Appendix")]})}
  if has(s("bibliography")) or has(s("bib_manual")){
    row(strong(L("参考文献","REFERENCES")),where:center,above:6pt,sticky:true)
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,hanging-indent:1.4em)
  }
  if has(s("figures")){pagebreak(weak:true);s("figures")}
  if has(s("tables")){pagebreak(weak:true);s("tables")}
}
