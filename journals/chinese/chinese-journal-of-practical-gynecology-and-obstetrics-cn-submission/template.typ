#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:[])
  let size=9pt
  let pitch=14.7pt
  let lead = pitch - size
  let face = zh-serif + latin-serif
  let sans = zh-sans + latin-serif
  let w = 165mm
  let authors = if meta.is_blind {()} else {meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).dedup()
  let en-unit(n)=all-units.find(u=>u.name==n and u.at("name_en",default:"")!="")
  let corresponding=authors.find(a=>a.at("corresponding",default:false)==true)
  let byline(english:false) = authors.filter(a=>not english or a.at("name_en",default:"")!="").map(a=>[
    #if english {a.name_en} else {a.name}
    #super([
      #if units.len()>1 {a.affiliation_list.map(u=>str(units.position(n=>n==u.name)+1)).dedup().join(",")}
      #if a.at("corresponding",default:false)==true {text("*")}
    ])
  ]).join(if english {[, ]} else {[，]})
  let unit-line(english:false)=units.enumerate().filter(((i,n))=>not english or en-unit(n)!=none).map(((i,n))=>[
    #if units.len()>1 {if english {super(str(i+1))}else{[#(i+1) ]}}#if english {en-unit(n).name_en} else {n}
  ]).join(if english {[; ]}else{[；]})
  let plain(c,fs:8.7pt,gap:4pt,where:left,font:face,weight:"regular",style:"normal")=block(width:100%,above:gap,below:gap,align(where,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:where==left)
    text(size:fs,font:font,weight:weight,style:style,top-edge:fs,bottom-edge:0pt,c)
  }))
  let private-field(label,k,fs:8pt,font:face)=if not meta.is_blind and g(k)!="" {
    plain([#strong(label)#g(k)],fs:fs,gap:3pt,font:font)
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let head=context {
    set text(font:face,size:8pt,top-edge:7.8pt,bottom-edge:0pt)
    let num=counter(page).get().first()
    grid(columns:(25pt,1fr,25pt),align:(left,center,right),
      if calc.rem(num,2)==0 {[·#(num)·]}else{[]},
      [中国实用妇科与产科杂志],
      if calc.rem(num,2)==1 {[·#(num)·]}else{[]}
    )
    line(length:100%,stroke:0.4pt)
  }
  let frame=(width:216mm,height:303mm,margin:(x:25.5mm,top:36mm,bottom:24mm),header:head,header-ascent:7mm,footer:none)
  set page(..frame,columns:2)
  set columns(gutter:6mm)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote.entry(separator:line(length:36mm,stroke:.45pt),clearance:8pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let front=block(width:100%,{
    plain([论　著],fs:13pt,font:face,gap:4pt)
    plain(meta.title,fs:21pt,font:face,weight:"bold",where:center,gap:9pt)
    if authors.len()>0 {plain(byline(),fs:10.5pt,where:center,font:zh-kai+latin-serif,gap:8pt)}
    pad(x:18pt,{
      if s("abstract")!=[] {plain([#text(font:sans,weight:"bold")[摘要：]#s("abstract")],fs:9pt,gap:5.4pt,font:zh-kai+latin-serif)}
      if meta.keywords_list.len()>0 {plain([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:9pt,gap:5.4pt,font:zh-kai+latin-serif)}
      if g("classification")!="" or g("document_code")!="" {
        plain([#if g("classification")!=""{[#strong[中图分类号：]#g("classification")]}#if g("document_code")!=""{[　　#strong[文献标志码：]#g("document_code")]}],fs:9pt,gap:5.4pt)
      }
      if g("title_en")!="" {plain(g("title_en"),fs:9pt,font:latin-serif,weight:"bold",gap:6pt)}
      if authors.any(a=>a.at("name_en",default:"")!="") {
        plain([#emph(byline(english:true))#if units.any(n=>en-unit(n)!=none){[. #emph(unit-line(english:true))]}],fs:9pt,font:latin-serif,gap:5.4pt)
      }
      if corresponding!=none and corresponding.at("email",default:"")!="" {
        plain([E-mail: #corresponding.email],font:latin-serif,fs:9pt,gap:5.4pt)
      }
      if s("abstract-en")!=[] {plain([#strong[Abstract: ]#s("abstract-en")],fs:9pt,font:latin-serif+zh-serif,gap:5.4pt)}
      if meta.keywords_en_list.len()>0 {plain([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif+zh-serif,gap:5.4pt)}
    })
  })
  let notes=if not meta.is_blind and (units.len()>0 or g("funding")!="" or g("author_bio")!="" or authors.any(a=>a.at("email",default:"")!="")){block(width:100%,{
    line(length:36mm,stroke:.45pt)
    private-field([基金项目：],"funding",fs:8pt)
    if units.len()>0 {plain([#strong[作者单位：]#unit-line()],fs:8pt,gap:4.5pt)}
    private-field([第一作者：],"author_bio",fs:8pt)
    let first=authors.first(default:none)
    if first!=none and first.at("email",default:"")!="" {plain([电子信箱：#first.email],fs:8pt,gap:4.5pt)}
    for a in authors.filter(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="") {
      plain([通信作者：#a.name，电子信箱：#a.email],fs:8pt,gap:4.5pt)
    }
  })}else{[]}
  context {
    if measure(front,width:w).height+measure(notes,width:(w - 6mm)/2).height>570pt{
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:10pt,front)
      if notes!=[]{place(bottom,scope:"column",float:true,clearance:8pt,notes)}
    }
  }
  let body=s("body")
  let heads=body.fields().at("children",default:(body,)).filter(x=>x.func()==heading)
  let initial=heads.first(default:none)
  let second=heads.at(1,default:none)
  let intro=initial!=none and initial.body in ([前言],[引言]) and (second==none or second.depth==1)
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if intro {ns.at(0)=ns.first()-1}
    if intro and ns.len()==1 and ns.first()==0 {[]}else if ns.len()<=3 {numbering("1.1",..ns)}else{numbering("（1）",ns.last())}
  })
  show heading: h => block(width:100%,above:lead,below:lead,sticky:true,{
    set par(first-line-indent:0pt,leading:lead)
    text(h,font:if h.level==1{sans}else if h.level==2{zh-kai+latin-serif}else{face},
      size:size,weight:if h.level==1{"bold"}else{"regular"})
  })
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption: c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set text(size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    c
  }))
  set table(stroke:(_,y)=>(top:if y==0{.75pt}else{none},bottom:if y==0{.45pt}else{none}),align:left+top,inset:(x:2.5pt,y:2.5pt))
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.where(kind:table): f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{x.body};tail}
      let note={show block:x=>if x.body.func()==align{x};tail}
      let carry=block(width:100%,above:pitch,below:pitch,breakable:measure(t).height>600pt,{
        block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption; align(center, text(size:8pt,weight:"bold",translation))})
        t
        note
      })
      if f.scope=="parent" and f.placement!=none {place(top,scope:"parent",float:true,clearance:5pt,carry);place.flush()}else{carry}
    }
  }
  set math.equation(numbering:"(1)",supplement:[式])
  body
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
  if s("appendix")!=[] { render-appendix(s("appendix")) }
  if not meta.is_blind {
    private-field([伦理审批　],"ethics")
    private-field([知情同意　],"consent")
    private-field([利益冲突　],"conflict")
    private-field([作者贡献声明　],"contributions")
    if s("acknowledgements")!=[] {plain([#strong[志谢　]#s("acknowledgements")],fs:8pt)}
  }
  if slots.at("bib_entries",default:()).len()>0 or s("bibliography") not in ([],none) {
    block(sticky:true,plain([参考文献],fs:10.3pt,where:center,weight:"bold",gap:6pt))
    render-bib(s("bibliography"),size:8pt,leading:5.6pt,entry-spacing:5.6pt)
  }
}
