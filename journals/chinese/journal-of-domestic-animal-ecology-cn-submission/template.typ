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
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let has(v)=v not in (none,[],[ ],"",())
  let part(k)=slots.at(k,default:none)
  let field(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let records=people.map(a=>a.affiliation_list).flatten()
  let institutions=records.map(a=>a.name).filter(has).dedup()
  let no(u)=str(institutions.position(x=>x==u)+1)
  let enrec(u)=records.find(a=>a.name==u and has(a.at("name_en",default:"")))
  let byline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let marks=a.affiliation_list.map(u=>u.name).filter(u=>u in institutions and (not en or enrec(u)!=none)).map(no).dedup()
    if has(n){[#n#if institutions.len()>1 and marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addr(en:false)=institutions.filter(u=>not en or enrec(u)!=none).map(u=>[#if institutions.len()>1{[#no(u). ]}#if en{enrec(u).name_en}else{u}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let band(c,size:11pt,font:zh-serif,bold:false,align-to:left,sticky:false)=if has(c){
    block(width:100%,above:6pt,below:6pt,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:align-to==left and not bold)
      align(align-to,c)
    })
  }
  band(meta.title,size:18pt,font:zh-strong,bold:true,align-to:center,sticky:true)
  band(byline(),size:12pt,align-to:center,sticky:institutions.len()>0)
  let u=addr()
  if u.len()>0{band([(#u.join("；"))],size:10.5pt,align-to:center,sticky:true)}
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  if not meta.is_blind and ((field("funding"),field("author_bio"),field("correspondence"),field("contact")).any(has) or mail.len()>0){
    footnote(numbering:_=>[],{
      if has(field("funding")){[#strong[【基金项目】]#field("funding")];parbreak()}
      if has(field("author_bio")){[#strong[【作者简介】]#field("author_bio")];parbreak()}
      if has(field("correspondence")) or mail.len()>0{[#strong[【通信作者】]#field("correspondence")#if mail.len()>0{[ E-mail: #mail.join("; ")]}];parbreak()}
      if has(field("contact")){[#strong[【联系方式】]#field("contact")]}
    })
    counter(footnote).update(0)
  }
  if has(part("abstract")){band([#strong[\[摘　要\]]　#part("abstract")])}
  if meta.keywords_list.len()>0{band([#strong[\[关键词\]]　#meta.keywords_list.join("；")])}
  if has(field("clc")) or has(field("document_code")){
    band([#if has(field("clc")){[#strong[\[中图分类号\]]　#field("clc")]}#if has(field("document_code")){h(2em);[#strong[\[文献标识码\]]　#field("document_code")]}],size:10.5pt)
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:it=>block(width:100%,above:6pt,below:6pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.8em)}#it.body])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(part("body")){part("body")}
  if has(part("appendix")){render-appendix(part("appendix"))}
  if has(field("ethics")){band([#strong[伦理声明：]#field("ethics")])}
  if not meta.is_blind and has(part("acknowledgements")){band([#strong[致谢：]#part("acknowledgements")])}
  if has(part("bib_manual")) or has(part("bibliography")){
    band([参考文献：],font:zh-strong,size:12pt,bold:true,sticky:true)
    render-bib(part("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
  band(field("title_en"),font:latin-serif,size:14pt,bold:true,align-to:center,sticky:true)
  band(byline(en:true),font:latin-serif,size:10.5pt,align-to:center,sticky:true)
  let eu=addr(en:true)
  if eu.len()>0{band(emph([(#eu.join("; "))]),font:latin-serif,size:10.5pt,align-to:center,sticky:true)}
  if has(part("abstract-en")){band([#strong[Abstract: ]#part("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{band([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
