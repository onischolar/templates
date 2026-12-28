#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten()
  let keys=units.map(u=>u.name).dedup()
  let indexed=keys.len()>1
  let unit-mark(i)=numbering("A",i+1)
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in ("",none)).map(a=>{
    let n=if en{a.name_en}else{a.name}
    let marks=a.affiliation_list.filter(u=>not en or units.any(r=>r.name==u.name and r.at("name_en",default:"") not in ("",none)))
      .map(u=>unit-mark(keys.position(k=>k==u.name))).dedup()
    [#n#if indexed and marks.len()>0{super(marks.join(","))}]
  }).join(if en{[, ]}else{[，]})
  let unit-line(en:false)=keys.enumerate().map(((i,k))=>{
    let r=units.find(u=>u.name==k and u.at("name_en",default:"") not in ("",none))
    let n=if en{if r==none{""}else{r.name_en}}else{k}
    if n!=""{if indexed{[#unit-mark(i). #n]}else{n}}
  }).filter(x=>x!=none).join(if en{[; ]}else{[；]})

  let size=10.29pt
  let pitch=17.44pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(top:104.9pt,bottom:68pt,x:82.3pt),numbering:"1",
    footer:context{
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},[#n])
    })
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)

  let centered(c,font:zh-serif,size:12pt,weight:"regular",gap:lead)=block(
    width:100%,above:gap,below:gap,sticky:true,align(center,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - size),spacing:lead,justify:false)
      c
    }))
  let field(label,c)=if c not in (none,"",[]){
    block(width:100%,above:3pt,below:3pt,{
      set par(first-line-indent:0pt,leading:6.1pt,spacing:6.1pt,justify:true)
      [#text(font:zh-sans,weight:"bold")[#label]#c]
    })
  }
  centered(meta.title,font:zh-kai,size:27.44pt,gap:25pt)
  if authors.len()>0{
    centered(names(),font:zh-kai,size:11.76pt,gap:11pt)
    if unit-line() not in ("",none,[]){
      centered([（#unit-line()）],font:zh-kai,size:10.29pt,gap:4pt)
    }
  }
  if has("abstract") or meta.keywords_list.len()>0 or g("classification")!="" or g("document_code")!="" or g("article_number")!="" or g("doi")!=""{
    pad(left:22pt,right:22pt,{
      set text(font:zh-fangsong,size:8.82pt,top-edge:8.82pt,bottom-edge:0pt)
      if has("abstract"){field([【摘　要】],s("abstract"))}
      field([【关键词】],meta.keywords_list.join("；"))
      if g("classification")!="" or g("document_code")!="" or g("doi")!=""{
        block(width:100%,{
          set par(first-line-indent:0pt,leading:6.1pt,spacing:6.1pt)
          if g("classification")!=""{[#text(font:zh-sans,weight:"bold")[【中图分类号】]#g("classification")#h(1em)]}
          if g("document_code")!=""{[#text(font:zh-sans,weight:"bold")[【文献标识码】]#g("document_code")#h(1em)]}
          if g("doi")!=""{[doi：#g("doi")]}
        })
      }
      field([【文章编号】],g("article_number"))
      field([【收稿日期】],g("received"))
    })
  }
  if not meta.is_blind and (authors.len()>0 or g("funding")!="" or g("author_bio")!="" or g("contact")!="" or g("author_id")!=""){
    pad(left:22pt,right:22pt,{
      set text(font:zh-fangsong,size:8.82pt,top-edge:8.82pt,bottom-edge:0pt)
      if g("funding")!="" or g("author_bio")!="" or g("contact")!="" or g("author_id")!=""{
        block(width:100%,above:7pt,below:7pt,align(left,line(length:35%,stroke:.45pt)))
      }
      field([【基金项目】],g("funding"))
      field([【作者简介】],g("author_bio"))
      field([【联系方式】],g("contact"))
      let mail=authors.filter(a=>a.at("email",default:"") not in ("",none))
        .map(a=>[#a.name：#a.email])
      if mail.len()>0{field([【电子邮箱】],mail.join("；"))}
      field([【身份证号】],g("author_id"))
      if has("acknowledgements"){field([【致谢】],s("acknowledgements"))}
    })
    pagebreak(weak:true)
  }

  let section(..n)={
    let p=n.pos()
    let x=p.last()
    if p.len()==1{[#numbering("一",x)、]}
    else if p.len()==2{[（#numbering("一",x)）]}
    else if p.len()==3{[#x. ]}
    else{[（#x）]}
  }
  set heading(numbering:section)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      if h.level==1{
        align(center,text(font:zh-kai,size:11.76pt,weight:"bold",[#n#h.body]))
      }else{
        pad(left:2em,text(font:zh-serif,size:size,[#n#h.body]))
      }
    })
  }
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:25%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:8.82pt,top-edge:8.82pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure:f=>{
    show block.where(above:.35em):set block(width:100%)
    f
  }
  show figure.caption:set text(font:zh-serif,size:10.29pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set table(stroke:(x,y)=>(top:if y==0{.8pt}else{.35pt},bottom:.35pt,left:none,right:none),
    align:(x,y)=>if y==0{center}else{left+top},inset:4pt)
  show table.cell:set text(font:zh-serif,size:8.82pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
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
  if has("appendix"){ render-appendix(s("appendix")) }
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:8.82pt,weight:"bold")[【参考文献】])
    render-bib(s("bibliography"),size:8.82pt,leading:6.1pt,hanging-indent:2em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(pitch)
    set text(font:latin-serif,size:size,lang:"en",top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    if g("title_en")!=""{
      centered(g("title_en"),font:latin-serif,size:13.72pt,weight:"bold",gap:lead)
    }
    if names(en:true) not in ("",none,[]){
      centered(names(en:true),font:latin-serif,size:10.29pt,gap:4pt)
    }
    if unit-line(en:true) not in ("",none,[]){
      centered(emph([(#unit-line(en:true))]),font:latin-serif,size:8.82pt,gap:4pt)
    }
    if has("abstract-en"){[#strong[Abstract: ]#s("abstract-en")];parbreak()}
    if meta.keywords_en_list.len()>0{[#strong[Key Words: ]#meta.keywords_en_list.join("; ")]}
  }
}
