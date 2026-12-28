#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  show: oni-caption-en-above
  let m(k)=meta.at(k,default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(x)=x not in (none,"",[],[ ])
  let en=meta.lang_code=="en"
  let label(zh,en-text)=if en{en-text}else{zh}
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:22mm),numbering:"1",number-align:bottom+center,columns:2)
  set columns(gutter:16pt)
  set text(font:if en{latin-serif}else{zh-serif},size:10.5pt,lang:if en{"en"}else{"zh"},top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:5pt,spacing:5pt,justify:true)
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
  let front={
  row(meta.title,font:if en{latin-serif}else{zh-strong},size:18pt,weight:"bold",pos:center,sticky:true)
  if authors.len()>0{
    row(author-line(english:en),font:if en{latin-serif}else{zh-serif},size:12pt,pos:center,sticky:true)
    for (i,u) in units.enumerate(){row([#(i+1). #u],size:10.5pt,pos:center,above:0pt,below:2pt)}
    if has(m("postal")){row(m("postal"),size:10.5pt,pos:center,above:0pt,below:2pt)}
  }
  if has(s("abstract")){row([#strong(label([摘要：],[Abstract:])) #s("abstract")],size:10.5pt,font:if en{latin-serif}else{zh-kai})}
  if both-zh{row([另填的中文摘要仍保留在原稿，请合并至主摘要后提交。],font:zh-serif,size:10.5pt)}
  if meta.keywords_list.len()>0{row([#strong(label([关键词：],[Keywords:])) #meta.keywords_list.join(if en{"; "}else{"；"})],size:10.5pt,font:if en{latin-serif}else{zh-serif})}
  if has(m("clc")){row([中图分类号：#m("clc")],size:10.5pt)}
  }
  let body-present=has(s("body")) or has(s("appendix")) or has(s("figures")) or has(s("tables")) or has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0
  if body-present{
    context{
      if measure(front,width:170mm).height < 400pt{place(top,scope:"parent",float:true,clearance:12pt,front)}
      else{set page(columns:1);front;pagebreak(weak:true)}
    }
  }else{set page(columns:1);front}
  if not meta.is_blind {
    let identity={
      if has(m("funding")){row([基金项目：#m("funding")],size:9pt,above:2pt,below:2pt)}
      let infos=authors.map(a=>[#a.name#if a.at("affiliation_list",default:()).len()>0{[，#a.affiliation_list.map(u=>u.name).filter(has).join("、")]}#if has(a.at("email",default:"")){[，#a.email]}]).join("；")
      if has(infos) or has(m("author_bio")){row([作者简介：#infos #m("author_bio")],size:9pt,above:2pt,below:2pt)}
      if has(m("contact")){row([通讯信息：#m("contact")],size:9pt,above:2pt,below:2pt)}
    }
    if has(identity){
      context{
        if measure(identity,width:82mm).height < 110pt{place(bottom,float:true,clearance:8pt,block(width:100%,{line(length:45mm,stroke:.5pt);identity}))}
        else{identity}
      }
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:if en{latin-serif}else{zh-strong},weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:10.5pt)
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
    set text(font:if en{latin-serif}else{zh-serif},size:9pt,weight:"regular")
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:label([式],[Equation]))
  s("body")
  if has(s("appendix")){ context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    let app-label = label([附录],[Appendix])
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  } }
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[#label([致谢],[Acknowledgments])];s("acknowledgements")}
  let entries=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  let keys=if has(m("reference_order")){m("reference_order").split().filter(has)}else{()}
  let ordered(es)=es.sorted(key:e=>{let i=keys.position(k=>k==e.key or k==e.id);if i==none{(1,0,e.order)}else{(0,i,e.order)}})
  if has(manual) or entries.len()>0{
    heading(numbering:none)[#label([参考文献],[References])]
    if has(manual){manual}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }else{
      let groups=("zh","ja","en","ru")
      let es=groups.map(g=>ordered(entries.filter(e=>e.lang==g))).flatten()+ordered(entries.filter(e=>e.lang not in groups))
      if es.len()>0{oni-bib-default(mode:"hanging",entries:es,hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
    }
  }
  let endmatter={
  if not en and has(m("title_en")){row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  if not en and authors.len()>0 and has(m("title_en")){
    row(author-line(english:true),font:latin-serif,size:12pt,pos:center,sticky:true)
    for (i,u) in units.enumerate(){
      let ue=all-units.find(v=>v.name==u).at("name_en",default:"")
      if has(ue){row([#(i+1). #ue],font:latin-serif,size:10pt,pos:center,above:1pt,below:2pt)}
    }
  }
  if not en and not meta.is_blind and has(m("postal_en")){row(m("postal_en"),font:latin-serif,size:10pt,pos:center)}
  if not en and has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:11pt)}
  if not en and meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  if en and has(m("title_zh")){row(m("title_zh"),font:zh-strong,size:14pt,weight:"bold",pos:center)}
  if en and has(s("abstract-zh")){row([#strong[摘要：] #s("abstract-zh")],font:zh-serif,size:11pt)}
  if en and has(m("keywords_zh")){row([#strong[关键词：] #m("keywords_zh")],size:11pt)}  }
  if has(endmatter){
    set page(columns:1)
    pagebreak(weak:true)
    endmatter
  }

}
