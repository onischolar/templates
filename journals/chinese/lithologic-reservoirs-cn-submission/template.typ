#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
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
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0{none}else{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  let has(x)=x not in (none,"",[])
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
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
  set page(paper:"a4",margin:(x:20mm,top:25mm,bottom:23mm),columns:2,numbering:"1",number-align:center+bottom)
  set columns(gutter:21pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,space:4pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
      align(pos,c)
    })
  }
  let front=block(width:100%,inset:(x:0mm),{
    row(meta.title,face:zh-strong,size:21pt,weight:"regular",pos:center,space:8pt)
    if people.len()>0{row(authors(),face:zh-serif,size:14pt,pos:center,space:8pt)}
    if names.len()>0{row([（#addr()）],face:zh-kai,size:10.5pt,pos:center)}
    if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")],face:zh-kai,size:10.5pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],face:zh-kai,size:10.5pt)}
    if has(m("clc")) or has(m("document_code")){row([#if has(m("clc")){[中图分类号：#m("clc")];h(2em)}#if has(m("document_code")){[文献标志码：#m("document_code")]}],size:10.5pt)}
    let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
      or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
    if has-english-content {
      if has(m("title_en")){row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,space:8pt)}
      if has(authors(en:true)){row(authors(en:true),face:latin-serif,size:10.5pt,pos:center)}
      if has(addr(en:true)){row(emph(addr(en:true)),face:latin-serif,size:9pt,pos:center)}
      if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:10.5pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:10.5pt)}
    }
  })
  context {
    if measure(front,width:170mm).height < 175mm{place(top,scope:"parent",float:true,clearance:8pt,front)}
    else{
      set page(columns:1)
      front
      pagebreak(weak:true)
    }
  }
  let notices=if people.len()>0{(
    if has(m("funding")){[基金项目：#m("funding")]},
    if has(m("author_bio")){[第一作者：#m("author_bio")]},
    if has(m("corresponding_bio")){[通信作者：#m("corresponding_bio")]},
    ..people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name Email: #a.email]),
  ).filter(has)}else{()}
  let footer-notes=block(width:100%,{
    set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    line(length:45%,stroke:.4pt)
    for n in notices {n;parbreak()}
  })
  if notices.len()>0{context{if measure(footer-notes,width:170mm).height < 76pt {place(bottom,scope:"parent",float:true,clearance:6pt,footer-notes)}}}
  let body=s("body")
  let hs=if body==none{()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=hs.at(0,default:none)
  let second=hs.at(1,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[Introduction]) and (second==none or second.fields().at("level",default:second.fields().at("depth",default:1))==1)
  set heading(numbering:(..v)=>{
    let nums=v.pos()
    if intro{nums.at(0)-=1}
    numbering("1.1.1",..nums)
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:5.25pt,sticky:true)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-serif,size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if has(s("appendix")){render-appendix(s("appendix"))}
  if people.len()>0 and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    row([参考文献],face:zh-strong,size:10.5pt,weight:"bold",pos:left,space:6pt,sticky:true)
    set par(first-line-indent:0pt,justify:false)
    render-bib(refs,size:8pt,leading:4pt,entry-spacing:4pt)
  }
  if notices.len()>0{context{if measure(footer-notes,width:170mm).height >= 76pt {for n in notices{row(n,size:9pt)}}}}
}
