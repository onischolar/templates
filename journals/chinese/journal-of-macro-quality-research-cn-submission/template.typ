#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,bottom:30mm,left:27.5mm,right:27.5mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:6pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(body,size:10.5pt,face:zh-serif,pos:left,weight:"regular",above:3pt,below:3pt,sticky:false)=if has(body){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,body)
    })
  }
  let lbl(k,v)=if has(v){row([#text(weight:"bold",font:zh-strong)[#k：]#v])}
  if not meta.is_blind and (authors.len()>0 or has(m("author_bio")) or has(m("contact")) or has(m("phone")) or has(m("funding")) or has(s("acknowledgements"))){
    row(meta.title,size:18pt,face:zh-strong,pos:center,weight:"bold",below:16pt)
    if authors.len()>0{
      for a in authors{
        row(a.name,size:12pt,face:zh-strong,weight:"bold",sticky:true)
        let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
        lbl("工作单位",units.join("；"))
        lbl("电子信箱",a.at("email",default:""))
      }
    }
    lbl("作者简介",m("author_bio"))
    lbl("通信地址",m("contact"))
    lbl("联系电话",m("phone"))
    lbl("基金项目",m("funding"))
    lbl("致谢",s("acknowledgements"))
    pagebreak(weak:true)
  }
  row(meta.title,size:18pt,face:zh-strong,pos:center,weight:"bold",below:10pt,sticky:true)
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[内容提要：]#s("abstract")])
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],below:8pt)
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)
    if has(s("abstract-en")){
      row([#text(weight:"bold")[Abstract: ]#s("abstract-en")],face:latin-serif)
    }
    if meta.keywords_en_list.len()>0{
      row([#text(weight:"bold")[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,below:10pt)
    }
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("(1)",n.last())}
  })
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){
    let app-label = [附录]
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
  }
  if has(s("notes")){s("notes")}
  let all=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if has(manual) or all.len()>0{
    heading(numbering:none)[参考文献]
    if has(manual){manual}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }else{
        if all.len()>0{
        let ordered=all.sorted(key:e=>e.order).filter(e=>e.lang=="zh")+all.sorted(key:e=>e.order).filter(e=>e.lang!="zh")
        oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
      }
    }
  }
}
