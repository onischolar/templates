#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:[])
  let size=10.5pt
  let pitch=15.7pt
  let lead = pitch - size
  let face = zh-serif + latin-serif
  let sans = zh-sans + latin-serif
  let w = 172mm
  let authors = if meta.is_blind {()} else {meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).dedup()
  let en-unit(n)=all-units.find(u=>u.name==n and u.at("name_en",default:"")!="")
  let corresponding=authors.find(a=>a.at("corresponding",default:false)==true)
  let byline(english:false)=authors.filter(a=>not english or a.at("name_en",default:"")!="").map(a=>{
    let n=if english {a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>str(units.position(x=>x==u.name)+1)).dedup().join(",")
    if units.len()>1 and ids!=none and ids!="" {[#n#super(ids)]}else{n}
  }).join(if english {[, ]}else{[，]})
  let unit-line(english:false)=units.enumerate().filter(((i,n))=>not english or en-unit(n)!=none).map(((i,n))=>[
    #if units.len()>1 {[#(i+1). ]}#if english {en-unit(n).name_en} else {n}
  ]).join(if english {[; ]}else{[；]})
  let plain(c,fs:8.7pt,gap:4pt,where:left,font:face,weight:"regular",style:"normal")=block(width:100%,above:gap,below:gap,align(where,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:where==left)
    text(size:fs,font:font,weight:weight,style:style,top-edge:fs,bottom-edge:0pt,c)
  }))
  let private-field(label,k,fs:8pt,font:face)=if not meta.is_blind and g(k)!="" {
    plain([#strong(label)#g(k)],fs:fs,gap:3pt,font:font)
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(paper:"a4",margin:(x:19mm,top:25mm,bottom:25mm),header:none,footer:none)
  set page(..frame,columns:2)
  set columns(gutter:7.48mm)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote.entry(separator:line(length:36mm,stroke:.45pt),clearance:8pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let front=block(width:100%,{
    plain([#meta.title#if not meta.is_blind and g("funding")!=""{super[\*]}],fs:18pt,font:sans,where:center,gap:8.5pt)
    if authors.len()>0 {plain(byline(),fs:12pt,where:center,font:zh-kai+latin-serif,gap:6pt)}
    if units.len()>0 {plain([（#unit-line()）],fs:9pt,where:center,gap:5pt)}
    if s("abstract")!=[] {plain([#text(font:sans)[摘　要：]#s("abstract")],fs:10.5pt,gap:5.2pt)}
    if meta.keywords_list.len()>0 {plain([#text(font:sans)[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,gap:5.2pt)}
    if g("classification")!="" or g("document_code")!="" or g("article_number")!="" {
      plain([#if g("classification")!=""{[#text(font:sans)[中图分类号：]#g("classification")]}#if g("document_code")!=""{[　　#text(font:sans)[文献标志码：]#g("document_code")]}#if g("article_number")!=""{[　　#text(font:sans)[文章编号：]#g("article_number")]}],fs:10.5pt,gap:5.2pt)
    }
    if g("title_en")!="" {plain(g("title_en"),fs:14pt,font:latin-serif,weight:"bold",where:center,gap:8.5pt)}
    if authors.any(a=>a.at("name_en",default:"")!="") {plain(byline(english:true),fs:10.5pt,font:latin-serif,where:center,gap:5pt)}
    if units.any(n=>en-unit(n)!=none){plain([(#unit-line(english:true))],fs:9pt,font:latin-serif,where:center,gap:5pt)}
    if s("abstract-en")!=[] {plain([#strong[Abstract: ]#s("abstract-en")],fs:10.5pt,font:latin-serif+zh-serif,gap:5.2pt)}
    if meta.keywords_en_list.len()>0 {plain([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,font:latin-serif+zh-serif,gap:5.2pt)}
  })
  context {
    if measure(front,width:w).height>570pt{
      set page(..frame,columns:1)
      front
    }else{
      place(top,scope:"parent",float:true,clearance:8.5pt,front)
    }
  }
  let body=s("body")
  let heads=body.fields().at("children",default:(body,)).filter(x=>x.func()==heading)
  let initial=heads.first(default:none)
  let second=heads.at(1,default:none)
  let intro=initial!=none and initial.body in ([前言],[引言],[绪论])
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if intro {ns.at(0)=ns.first()-1}
    if ns.len()<=3 {numbering("1.1",..ns)}else{numbering("（1）",ns.last())}
  })
  show heading: h => block(width:100%,above:8.5pt,below:8.5pt,sticky:true,{
    set par(first-line-indent:0pt,leading:lead)
    text(h,font:face,
      size:size,weight:"bold")
  })
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption: c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set text(size:7.5pt,weight:"regular")
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    c
  }))
  show figure.where(kind:image): f=>context {
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none {f} else if bits.len() < 2 {let carry=block(width:100%,above:pitch,below:pitch,breakable:block.breakable,align(center,{f.body;v(5pt);f.caption}));if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,carry)}else{carry}}
    else {
      let panel=bits.first()
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Fig. #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:7.5pt,[注：#x.body.body]))};tail}
      let carry=block(width:100%,above:10pt,below:10pt,breakable:block.breakable,align(center,{
        panel
        v(5pt)
        f.caption
        set text(size:7.5pt)
        translation
        note
      }))
      if f.scope=="parent" and f.placement!=none {place(top,scope:"parent",float:true,clearance:6pt,carry)}else{carry}
    }
  }
  set table(stroke:(_,y)=>(top:if y==0{1.5pt}else{none},bottom:if y==0{.5pt}else{none}),align:left+top,inset:(x:2.5pt,y:2.5pt))
  show table:set text(size:7.5pt)
  show table: t=>align(center,block(breakable:true,stroke:(bottom:1.5pt),t))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.where(kind:table): f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Table #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:7.5pt,[注：#x.body.body]))};tail}
      let carry=block(width:100%,above:pitch,below:pitch,breakable:measure(t).height>600pt,{
        block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption; align(center, text(size:7.5pt,translation))})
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
  if not meta.is_blind and s("acknowledgements")!=[] {plain([#strong[致谢：]#s("acknowledgements")],fs:9pt)}
  if slots.at("bib_entries",default:()).len()>0 or s("bibliography") not in ([],[ ],none) {
    block(sticky:true,plain([参　考　文　献],fs:10.5pt,where:center,font:sans,weight:"bold",gap:8.5pt))
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    if slots.at("bib_entries",default:()).len()>0 and tr.len()>0 {
      let items=slots.bib_entries.map(e=>{
        let v=tr.find(x=>x.first()==e.key)
        if e.lang=="zh" and v!=none {e.insert("body",[#e.body#linebreak()#text(v.last(),font:latin-serif)])}
        e
      })
      set text(size:9pt)
      render-bib(slots.at("bib_manual", default: none),size:9pt,leading:6.7pt,entry-spacing:6.7pt)
      oni-bib-default(entries:items,leading:6.7pt,entry-spacing:6.7pt)
    } else {render-bib(s("bibliography"),size:9pt,leading:6.7pt,entry-spacing:6.7pt)}
  }
  if not meta.is_blind {
    if g("received_date")!="" or g("revised_date")!="" {
      plain([#if g("received_date")!=""{[收稿日期：#g("received_date")]}#if g("revised_date")!=""{[#if g("received_date")!=""{[；]}修回日期：#g("revised_date")]}],fs:9pt,gap:5pt)
    }
    private-field([\*基金项目：],"funding",fs:9pt)
    private-field([作者简介：],"author_bio",fs:9pt)
    private-field([通信作者：],"corresponding_bio",fs:9pt)
    for a in authors.filter(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="") {plain([通信作者：#a.name，E-mail: #a.email],fs:9pt,gap:5pt)}
  }
}
