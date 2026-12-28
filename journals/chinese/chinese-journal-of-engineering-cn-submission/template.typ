#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{4pt}else{0pt},{
      set text(font:zh-serif,size:9pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(left,p.note)
    })}
    if p.above{caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if ns.len()>0 or a.at("corresponding",default:false){super([#if ns.len()>0{[ #ns.join(",")\) ]}#if a.at("corresponding",default:false){text("*")}])}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>0{[#idx(x)\) ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:26mm),header:context{
    let n=counter(page).get().first()
    if n==1{
      align(center,text(font:zh-strong,weight:"bold",size:18pt)[《工程科学学报》编辑部])
    }
    line(length:100%,stroke:.5pt)
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false,space:4.5pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:a==left and not bold)
      align(a,c)
    })
  }
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  let date=f("received")
  let funding=f("funding")
  let title-note=if not meta.is_blind and (has(date) or has(funding)){
    footnote({
      if has(date){[#strong[收稿日期：]#date];parbreak()}
      if has(funding){[#strong[基金项目：]#funding]}
    })
  }
  row([#meta.title#title-note],size:21pt,font:zh-strong,bold:true,a:left,sticky:true,space:7pt)
  row(authorline(),size:14pt,font:zh-serif,a:left,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row(u.join("  "),size:7.5pt,a:left,sticky:true)}
  if not meta.is_blind and (has(f("correspondence")) or mail.len()>0){
    row([#text("*") 通信作者：#f("correspondence") #if mail.len()>0{[E-mail: #mail.join("; ")]}],size:7.5pt,a:left)
  }
  if not meta.is_blind and has(f("contact")){row(f("contact"),size:7.5pt)}
  if has(s("abstract")){row([#strong[摘 要] #s("abstract")],size:9pt,space:6pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词] #meta.keywords_list.join("；")],size:9pt)}
  if has(f("clc")){row([#strong[分类号] #f("clc")],size:9pt)}
  row(f("title_en"),font:latin-serif,size:15pt,bold:true,a:left,sticky:true,space:6pt)
  if has(authorline(en:true)){row(emph(authorline(en:true)),font:latin-serif,size:14pt,a:left,sticky:true)}
  let eu=unitline(en:true)
  if eu.len()>0{row(eu.join(linebreak()),font:latin-serif,size:7.5pt,a:left,sticky:true)}
  if not meta.is_blind and mail.len()>0{row([#text("*") Corresponding author, E-mail: #mail.join("; ")],font:latin-serif,size:7.5pt)}
  if has(s("abstract-en")){row([#strong[ABSTRACT] #s("abstract-en")],font:latin-serif,size:9pt,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[KEY WORDS] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
  let hnum(..ns)={
    let n=ns.pos()
    numbering("1.1",..n)
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show heading:it=>{
    let intro=it.level==1 and it.body in ([引言],[前言],[Introduction])
    if intro{counter(heading).update(0)}else{block(width:100%,above:4pt,below:4pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}#it.body])}
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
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
  if has(s("appendix")){ render-appendix(s("appendix")) }
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt)}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参考文献],font:zh-strong,bold:true,size:12pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:3pt,hanging-indent:2em)
  }
}
