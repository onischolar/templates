#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  let render-appendix(doc) = context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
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
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  }
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0{none}else{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  let has(x)=x not in (none,"",[])
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let body-size=12pt
  let lead=if m("line_spacing")=="2"{12pt}else{6pt}
  let rapid=m("article_type")=="rapid"
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(has).dedup()
  let en-unit(n)=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let authors(en:false)=people.map(a=>{
    let name=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(name) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .'’-]+$"))!=none{name=a.name}
    let ix=a.at("affiliation_list",default:()).map(u=>names.position(n=>n==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    if has(name){[#name#if names.len()>1 and ix.len()>0{super(ix.join(","))}]}
  }).filter(has).join(if en{[, ]}else{[　]})
  let addr(en:false)=names.enumerate().filter(((i,n))=>not en or en-unit(n)!=none).map(((i,n))=>{
    let v=if en{en-unit(n).name_en}else{n}
    if names.len()>1{[#(i+1). #v]}else{v}
  }).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:23mm,top:25mm,bottom:23mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:body-size,lang:"zh",top-edge:body-size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,face:zh-serif,size:12pt,weight:"regular",pos:left,space:4pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:pos==left)
      align(pos,c)
    })
  }
  let front=block(width:100%,inset:(x:7.5mm),{
    row([#meta.title#if people.len()>0 and (has(m("funding")) or has(m("author_bio")) or has(m("corresponding_bio")) or people.any(a=>has(a.at("email",default:"")))){super[\*]}],face:zh-serif,size:16pt,weight:"bold",pos:center,space:6pt)
    if people.len()>0{row(authors(),face:zh-serif,size:12pt,pos:center,space:6pt)}
    if names.len()>0{row([（#addr()）],face:zh-serif,size:12pt,pos:center)}
    if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")],face:zh-serif,size:10.5pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],face:zh-serif,size:10.5pt)}
    if has(m("clc")){row([中图分类号：#m("clc")],size:10.5pt)}
    let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
      or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
    if has-english-content {
      if has(m("title_en")){row(m("title_en"),face:latin-serif,size:16pt,weight:"bold",pos:center,space:8pt)}
      if has(authors(en:true)){row(authors(en:true),face:latin-serif,size:12pt,pos:center)}
      if has(addr(en:true)){row([(#addr(en:true))],face:latin-serif,size:12pt,pos:center)}
      if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],face:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
    }
  })
  front
  let notices=if people.len()>0{(
    if has(m("funding")){[\* 基金项目：#m("funding")]},
    if has(m("author_bio")){[第一作者简介：#m("author_bio")]},
    if has(m("corresponding_bio")){[通讯作者：#m("corresponding_bio")]},
    ..people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name Email: #a.email]),
  ).filter(has)}else{()}
  let footer-notes=block(width:100%,{
    set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    line(length:45%,stroke:.4pt)
    for n in notices {n;parbreak()}
  })
  if notices.len()>0{context{if measure(footer-notes,width:164mm).height < 76pt {place(bottom,float:true,clearance:6pt,footer-notes)}}}
  let body=s("body")
  let hs=if body==none{()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=hs.at(0,default:none)
  let second=hs.at(1,default:none)
  let intro=not rapid and first!=none and first.body in ([引言],[前言],[Introduction]) and (second==none or second.fields().at("level",default:second.fields().at("depth",default:1))==1)
  set heading(numbering:if rapid{none}else{(..v)=>{
    let nums=v.pos()
    if intro{if nums.first()==1{return []};nums.at(0)-=1}
    numbering("1.1.1",..nums)
  }})
  show heading.where(level:1):h=>if intro and h.body in ([引言],[前言],[Introduction]){[]}else{h}
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-serif,size:9pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if people.len()>0 and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    row([参 考 文 献],face:zh-strong,size:10.5pt,weight:"bold",pos:center,space:6pt,sticky:true)
    set par(first-line-indent:0pt,justify:false)
    render-bib(refs,size:12pt,leading:lead,entry-spacing:lead)
  }
  if has(s("figures")){s("figures")}
  if has(m("innovation")){heading(numbering:none)[创新点说明];row(m("innovation"))}
  if notices.len()>0{context{if measure(footer-notes,width:164mm).height >= 76pt {for n in notices{row(n,size:9pt)}}}}
}
