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
  show: oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let aa=if meta.is_blind{()}else{meta.authors}
  let all=aa.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all.dedup(key:u=>u.name)
  let en-unit(u)=all.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let author-name(a,english:false)={
    let n=if english{a.at("name_en",default:"")}else{a.name}
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super(text("*"))}]
  }
  let row(c,size:10pt,font:zh-serif,weight:"regular",style:"normal",pos:left,above:4pt,below:4pt,sticky:false,indent:0em)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),leading:calc.max(3pt,15pt - size),spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(top:62.4pt,bottom:62.4pt,left:62.4pt,right:62.4pt),numbering:"1",number-align:center+bottom,footer-descent:18pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  set footnote.entry(indent:0pt,clearance:10pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  let first=aa.first(default:none)
  let fs=(
    if has(g("funding")){[#text(font:zh-strong,"[基金项目]") #g("funding")]},
    if has(g("funding_en")){text(font:latin-serif,[Funding: #g("funding_en")])},
    if has(g("author_bio")){[#text(font:zh-strong,"[作者简介]") #g("author_bio")]},
    if has(g("author_phone")){[第一作者电话：#g("author_phone")]},
    if first!=none and has(first.at("email",default:"")){[第一作者 E-mail: #first.email]},
    aa.filter(a=>a.at("corresponding",default:false)).map(a=>[
      #text(font:zh-strong,"[通信作者]") #a.name#if has(a.at("email",default:"")){[，E-mail: #a.email]}
    ]).join("；"),
    if has(g("corresponding_bio")){[#g("corresponding_bio")]},
    if has(g("corresponding_phone")){[通信作者电话：#g("corresponding_phone")]}
  ).filter(has)
  let star(_)=text("*")
  row([#meta.title#if not meta.is_blind and fs.len()>0{footnote(numbering:star,fs.join(linebreak()))}],
    size:18pt,font:zh-strong,weight:"bold",above:10pt,below:8pt,sticky:true)
  if not meta.is_blind and fs.len()>0{counter(footnote).update(0)}
  if aa.len()>0{row(aa.map(a=>author-name(a)).join("，"),font:zh-kai,size:10pt,sticky:true)}
  if units.len()>0{
    let addr=units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u.name]).join("；")
    row(addr,size:9pt,sticky:true)
  }
  if has(s("abstract")){row([#text(font:zh-strong,"[摘要]")#h(.5em)#s("abstract")],size:9pt,indent:2em)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,"[关键词]")#h(.5em)#meta.keywords_list.join("；")],size:9pt,indent:2em)}
  if has(g("clc")){row([#text(font:zh-strong,"[中图分类号]") #g("clc")],size:8pt)}
  if has(g("title_en")){row(g("title_en"),size:12pt,font:latin-serif,weight:"bold",above:10pt,sticky:true)}
  let en-names=aa.filter(a=>has(a.at("name_en",default:""))).map(a=>author-name(a,english:true))
  if en-names.len()>0{row(en-names.join(", "),size:10pt,font:latin-serif,sticky:true)}
  let en-addresses=units.enumerate().filter(((i,u))=>en-unit(u)!=none).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u).name_en])
  if en-addresses.len()>0{row(en-addresses.join("; "),size:9pt,font:latin-serif,style:"italic",sticky:true)}
  if has(s("abstract-en")){row([#strong("[Abstract]") #s("abstract-en")],size:9pt,font:latin-serif,indent:2em)}
  if meta.keywords_en_list.len()>0{row([#strong("[Key words]") #meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif,indent:2em,below:10pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10pt,weight:"bold")
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure(gap:5pt,placement:none)
  show figure:set block(above:8pt,below:8pt)
  show figure:set text(font:zh-serif,size:8pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(font:zh-serif,size:8pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([#text(font:zh-strong)[志谢：]#s("acknowledgements")])}
  let entries=s("bib_entries")
  let manual=s("bib_manual")
  if entries.len()>0 or has(manual){
    row(text("[参考文献]"),size:9pt,font:zh-strong,above:10pt,sticky:true)
    let corrections=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let exact=entries.map(e=>{
      let v=corrections.find(x=>x.first()==e.key)
      if v!=none{e.insert("body",text(v.last()))}
      e
    })
    if has(manual){render-bib(manual,size:8pt,leading:4.5pt)}
    if exact.len()>0{set text(size:8pt);oni-bib-default(entries:exact,mode:"grid",leading:4.5pt)}
  }
}
