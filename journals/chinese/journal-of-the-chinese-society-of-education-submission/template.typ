#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let render-appendix(doc, appendix-label: "附录") = context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { appendix-label + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: text(appendix-label))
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
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-caption-en-above
  let m(k)=meta.at(k,default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(x)=x not in (none,"",[],[ ])
  let en=meta.lang_code=="en"
  let label(zh,en-text)=if en{en-text}else{zh}
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:if en{latin-serif}else{zh-serif},size:12pt,lang:if en{"en"}else{"zh"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:pos==left)
      align(pos,c)
    })
  }
  let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
  let all-units=authors.map(a=>a.at("affiliation_list",default:()).filter(u=>has(u.name))).flatten()
  let unit-number(a)=a.at("affiliation_list",default:()).map(u=>units.position(v=>v==u.name)).filter(x=>x!=none).map(x=>str(x+1)).dedup().join(",")
  let author-line(english:false)=authors.map(a=>{
    let e=a.at("name_en",default:"")
    let name=if english and has(e){e}else if not english or en{a.name}else{""}
    if has(name){
      name
      let nums=unit-number(a)
      if has(nums){super(nums)}
      if has(m("corresponding")) and a.name==m("corresponding"){super([\*])}
    }
  }).filter(has).join(h(1em))
  row(meta.title,font:if en{latin-serif}else{zh-strong},size:18pt,weight:"bold",pos:center,sticky:true)
  if authors.len()>0{
    row(author-line(english:en),font:if en{latin-serif}else{zh-serif},size:12pt,pos:center,sticky:true)
    for (i,u) in units.enumerate(){row([#(i+1). #u],size:10.5pt,pos:center,above:0pt,below:2pt)}
  }
  if has(s("abstract")){row([#strong(label([摘要：],[Abstract:])) #s("abstract")],size:11pt,font:if en{latin-serif}else{zh-serif})}
  if both-zh{row([另填的中文摘要仍保留在原稿，请合并至主摘要后提交。],font:zh-serif,size:10.5pt)}
  if meta.keywords_list.len()>0{row([#strong(label([关键词：],[Keywords:])) #meta.keywords_list.join(if en{"; "}else{"；"})],size:11pt,font:if en{latin-serif}else{zh-serif})}
  if not meta.is_blind and has(m("funding")){row([#label([基金项目：],[Funding:]) #m("funding")],size:10.5pt)}
  set heading(numbering:(..v)=>{let n=v.pos();if en{numbering("1.1",..n)}else{numbering(("一、","（一）","1.","（1）").at(calc.min(3,n.len()-1)),n.last())}})
  show heading:set text(font:if en{latin-serif}else{zh-strong},weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:label([图],[Figure]))
  show figure.where(kind:table):set figure(supplement:label([表],[Table]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:if en{latin-serif}else{zh-serif},size:11pt,weight:"regular")
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:label([式],[Equation]))
  s("body")
  if has(s("appendix")){render-appendix(s("appendix"), appendix-label: if en{"Appendix"}else{"附录"})}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[#label([致谢],[Acknowledgments])];s("acknowledgements")}
  if has(s("bibliography")){heading(numbering:none)[#label([参考文献],[References])];set par(first-line-indent:0pt);s("bibliography")}
  if not en and has(m("title_en")){row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  if not en and authors.len()>0 and has(m("title_en")){
    row(author-line(english:true),font:latin-serif,size:12pt,pos:center,sticky:true)
    for (i,u) in units.enumerate(){
      let ue=all-units.find(v=>v.name==u).at("name_en",default:"")
      if has(ue){row([#(i+1). #ue],font:latin-serif,size:10pt,pos:center,above:1pt,below:2pt)}
    }
  }
  if not en and has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:11pt)}
  if not en and meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  if en and has(m("title_zh")){row(m("title_zh"),font:zh-strong,size:14pt,weight:"bold",pos:center)}
  if en and has(s("abstract-zh")){row([#strong[摘要：] #s("abstract-zh")],font:zh-serif,size:11pt)}
  if en and has(m("keywords_zh")){row([#strong[关键词：] #m("keywords_zh")],size:11pt)}
  if not meta.is_blind{
    if has(m("author_bio")){row([#label([作者简介：],[Author biography:]) #m("author_bio")],size:10.5pt)}
    if has(m("contact")){row([#label([通讯信息：],[Contact:]) #m("contact")],size:10.5pt)}
    for a in authors{if has(a.at("email",default:"")){row([#a.name: #a.email],size:10.5pt)}}
  }
}
