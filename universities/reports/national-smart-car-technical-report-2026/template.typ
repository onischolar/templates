#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let private(k)=if meta.is_blind {""} else {m(k)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let headname=[第二十一届全国大学生智能汽车竞赛技术报告]
  let frame=(paper:"a4",margin:(top:40mm,bottom:32mm,x:32mm),numbering:none)
  let no-indent(body)={
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
    body
  }
  let blank(l)=calc.even(l.page()) and (query(<smart-end>)+query(<smart-auth-start>)).any(x=>x.location().page()+1==l.page())
  let hit(l,key)=query(key).find(x=>x.location().page()<=l.page())
  let folio(l,style,root)={
    let node=hit(l,root)
    if node!=none and not blank(l) {
      let p=l.page()-node.location().page()+1
      align(center,text(numbering(style,p),font:latin-serif,size:10.5pt))
    }
  }
  let recto()={
    [#metadata(none) <smart-end>]
    pagebreak(to:"odd",weak:true)
  }
  let chapters=heading.where(level:1)
  let numbered(..a)=if a.pos().len()==0 {[]} else if a.pos().len()==1 {[第#numbering("一",a.pos().first())章]} else {numbering("1.1",..a.pos())}
  let latest(l)=query(chapters).filter(h=>h.numbering!=none and h.location().page()<=l.page()).at(-1,default:none)
  set document(title:meta.title,author:names)
  set page(..frame,header:none,footer:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:20pt,justify:true)
  page(..frame,background:rect(width:204mm,height:291mm,stroke:.45pt),{
    v(12mm)
    align(center,no-indent(text([第二十一届全国大学生#linebreak() 智能汽车竞赛],font:zh-kai,size:22pt,weight:"bold")))
    v(14mm)
    align(center,no-indent(text([技　术　报　告],font:song,size:36pt,weight:"bold")))
    if private("papers")!="" {v(22mm);align(center,no-indent(underline(private("papers"))))}
    v(1fr)
    no-indent(align(center,block(width:116mm,grid(columns:(34mm,1fr),row-gutter:12pt,align:left+horizon,
      ..([学　　校：],[队伍名称：],[参赛队员：],[带队教师：]).zip((private("school"),private("team"),names.join("、"),private("advisers")))
        .map(((k,x))=>(text(k,font:zh-fangsong,size:16pt),text(x,font:zh-fangsong,size:16pt))).flatten()))))
    v(36mm)
  })
  set page(..frame,numbering:"I",header:none,footer-descent:5.4mm,footer:context folio(here(),"I",<smart-front>))
  if private("authorization")!="" {
    recto();counter(page).update(1);[#metadata(none) <smart-front> #metadata(none) <smart-auth-start>]
    oni-embed-pdf-pages(private("authorization"))
    recto()
  } else {
    recto();counter(page).update(1);[#metadata(none) <smart-front>]
  }
  set heading(numbering:numbered)
  show heading: set block(above:14pt,below:12pt)
  show heading: set text(font:hei,size:12pt,weight:"regular")
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set text(size:15pt)
  show heading.where(level:1): set block(below:20pt)
  show heading.where(level:2): set text(size:14pt)
  show heading.where(level:3): set text(weight:"bold")
  show heading.where(level:3): set block(below:6pt)
  show heading.where(level:4): set block(below:6pt)
  let middle(body)=block(width:100%,sticky:true,above:0pt,below:20pt,align(center,no-indent(text(body,font:hei,size:15pt))))
  context if query(heading.where(outlined:true)).len()>0 {
    no-indent(outline(title:[目录],depth:3,indent:1.5em))
  }
  if "symbols" in slots {
    recto();middle[主要符号表];slots.symbols
  }
  set page(..frame,
    numbering:"1",header-ascent:12mm,footer-descent:5.4mm,
    header:context {
      let l=here()
      let h=latest(l)
      if h!=none and h.location().page()!=l.page() and not blank(l) {
        if calc.even(l.page()) {align(left,text(headname,font:song,size:10.5pt))}
        else {
          let n=counter(heading).at(h.location()).at(0,default:1)
          align(right,text([第#numbering("一",n)章　#h.body],font:song,size:10.5pt))
        }
      }
    },
    footer:context folio(here(),"1",<smart-main>),
  )
  recto();counter(page).update(1);[#metadata(none) <smart-main>]
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let es=math.equation.where(block:true)
  let grp(l)={
    let ap=query(<smart-appendix>).filter(v=>v.location().page()<=l.page()).at(-1,default:none)
    let h=latest(l)
    if ap!=none {ap.value} else if h!=none {str(counter(heading).at(h.location()).at(0,default:1))} else {"1"}
  }
  let local-num(sel,n,equation:false)=context {
    let seq=query(sel)
    let item=seq.at(n - 1,default:none)
    if item!=none {
      let key=grp(item.location())
      let there=query(<smart-appendix>).any(v=>v.location().page()<=item.location().page())
      let item-no=seq.slice(0,n).filter(x=>grp(x.location())==key).len()
      if there {[#(key)-#item-no]}
      else if equation {[#n]}
      else {[#key.#item-no]}
    } else {str(n)}
  }
  show figure.where(kind:image): set figure(numbering:n=>local-num(fs,n))
  show figure.where(kind:table): set figure(numbering:n=>local-num(ts,n))
  set math.equation(numbering:n=>[公式#local-num(es,n,equation:true)],number-align:right+horizon)
  show figure.caption: set align(center)
  show figure.caption: set text(font:song,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure: set block(above:20pt,below:20pt)
  show math.equation.where(block:true): set block(above:20pt,below:20pt)
  if "introduction" in slots {let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[引言]};slots.introduction}
  {
    show heading.where(level:1): h=>{if h.numbering!=none{recto()};h}
    slots.body
  }
  if "conclusion" in slots {recto();{
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[结论] }; section-content
  }}
  let rear=slots.bibliography not in (none,[]) or "appendix" in slots or "research-paper" in slots
  if rear {
    set page(..frame,numbering:"I",header:none,footer:context folio(here(),"I",<smart-rear>),footer-descent:5.4mm)
    recto();counter(page).update(1);[#metadata(none) <smart-rear>]
    if slots.bibliography not in (none,[]) {
      heading(numbering:none,outlined:true)[参考文献]
      render-bib(slots.bibliography,size:10.5pt,leading:6.5pt,entry-spacing:9.5pt)
    }
    let start-append(letter,title:[],source:none)={
      recto();[#metadata(letter) <smart-appendix>]
      rehead(source,[附录#letter#if title!=[]{[　#title]}])
    }
    let a=0
    if "appendix" in slots {
      let src=slots.appendix
      let parts=if src.func()==[].func(){src.children}else{(src,)}
      let root(it)=it.func()==heading and it.depth==1
      if not parts.any(root){a+=1;start-append(numbering("A",a))}
      for x in parts {
        if root(x) {a+=1;start-append(numbering("A",a),title:x.body,source:x)}
        else {x}
      }
    }
    if "research-paper" in slots {
      a+=1;start-append(numbering("A",a));slots.at("research-paper")
    }
  }
}
