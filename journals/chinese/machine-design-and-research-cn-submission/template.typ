#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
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
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0 {none}else{block({[（续）];v(4pt)})},repeat-caption:true)
  let has(v)=v not in (none,"",[])
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs=units.map(u=>u.name).filter(has).dedup()
  let en-org(n)=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let person(en:false)=people.map(a=>{
    let name=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(name) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .'’-]+$"))!=none{name=a.name}
    if en and has(name){
      let words=name.split(" ").filter(has)
      if words.len()>1{name=upper(words.first())+" "+words.slice(1).join(" ")}
    }
    let nums=a.at("affiliation_list",default:()).map(u=>orgs.position(x=>x==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    if has(name){[#name#if a.at("corresponding",default:false) or orgs.len()>1 and nums.len()>0{super([#if a.at("corresponding",default:false){text("*")}#if orgs.len()>1{nums.join(",")}])}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=orgs.enumerate().filter(((i,n))=>not en or en-org(n)!=none).map(((i,n))=>{
    let value=if en{en-org(n).name_en}else{n}
    if orgs.len()>1{[#(i+1). #value]}else{value}
  }).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:19.05mm,right:19.05mm,top:25.4mm,bottom:20mm),columns:2,numbering:"1",number-align:center+bottom,header:align(center,{
    set text(font:zh-serif,size:12pt)
    [机械设计与研究]
    v(2pt)
    line(length:100%,stroke:.45pt)
  }))
  set columns(gutter:21.25pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let front-row(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,space:3pt)=if has(c){
    block(width:100%,above:space,below:space,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
      align(pos,c)
    })
  }
  let front=block(width:100%,inset:(left:6mm,right:8mm),{
    front-row(meta.title,face:zh-fangsong,size:26pt,pos:center,space:8pt)
    if people.len()>0{front-row(person(),face:zh-sans,pos:center,space:5pt)}
    if orgs.len()>0{front-row([（#address()）],face:zh-fangsong,pos:center)}
    let emails=people.filter(a=>has(a.at("email",default:""))).map(a=>a.email)
    if emails.len()>0{front-row([E-mail: #emails.join("; ")],face:latin-serif,pos:center)}
    if has(s("abstract")){front-row([#text(font:zh-sans)[摘　要：]#s("abstract")],face:zh-fangsong)}
    if meta.keywords_list.len()>0{front-row([关键词：#meta.keywords_list.join("；")],face:zh-sans)}
    if has(m("clc")) or has(m("document_code")){front-row([#if has(m("clc")){[中图分类号：#m("clc")];h(2em)}#if has(m("document_code")){[文献标识码：#m("document_code")] }])}
    let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
      or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
    if has-english-content {
      if has(m("title_en")){front-row(m("title_en"),face:latin-serif,size:14pt,pos:center,space:5pt)}
      if has(person(en:true)){front-row(person(en:true),face:latin-serif,pos:center)}
      if has(address(en:true)){front-row([(#address(en:true))],face:latin-serif,pos:center)}
      if has(s("abstract-en")){front-row([#strong[Abstract:] #s("abstract-en")],face:latin-serif)}
      if meta.keywords_en_list.len()>0{front-row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
    }
  })
  context {
    if measure(front,width:172mm).height < 190mm {place(top,scope:"parent",float:true,clearance:8pt,front)}
    else{
      set page(columns:1)
      front
      pagebreak(weak:true)
    }
  }
  let fund=block(width:100%,{
    set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    [基金项目：#m("funding")]
  })
  if people.len()>0 and has(m("funding")){
    context {
      if measure(fund,width:172mm).height < 42pt {
        place(bottom,scope:"parent",float:true,clearance:6pt,fund)
      }
    }
  }
  let body=s("body")
  let hs=if body==none{()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=hs.at(0,default:none)
  let second=hs.at(1,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[Introduction]) and (second==none or second.fields().at("level",default:second.fields().at("depth",default:1))==1)
  set heading(numbering:(..v)=>{
    let nums=v.pos()
    if intro {if nums.first()==1{return []};nums.at(0)-=1}
    numbering("1.1.1",..nums)
  })
  show heading.where(level:1): h=>if intro and h.body in ([引言],[前言],[Introduction]){[]}else{h}
  show heading:set text(font:zh-sans,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-fangsong,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5pt,below:5pt,sticky:true)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-serif,size:7.5pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if has(s("appendix")){render-appendix(s("appendix"))}
  if people.len()>0 and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    front-row([参考文献],face:zh-fangsong,size:10.5pt,space:5pt)
    set par(first-line-indent:0pt,justify:false)
    render-bib(refs,size:10.5pt,leading:3pt,entry-spacing:3pt)
  }
  if people.len()>0{
    if has(m("author_bio")){front-row([作者简介：#m("author_bio")],face:zh-kai,size:7.5pt)}
    if has(m("corresponding_bio")){front-row([通信作者：#m("corresponding_bio")],face:zh-kai,size:7.5pt)}
    if has(m("funding")){
      context {
        if measure(fund,width:172mm).height >= 42pt {front-row([基金项目：#m("funding")],size:9pt)}
      }
    }
    if has(m("project_details")){front-row([项目信息：#m("project_details")],size:9pt)}
    if has(m("contributions")){front-row([作者贡献：#m("contributions")],size:9pt)}
  }
}
