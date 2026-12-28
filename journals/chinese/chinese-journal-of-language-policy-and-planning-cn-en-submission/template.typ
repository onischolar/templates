#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let en=meta.lang_code=="en"
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let fnt=if en{latin-serif}else{zh-serif}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let cover=authors.len()>0 or (not meta.is_blind and (has(p("author_bio")) or has(p("contact"))))
  set page(paper:"a4",margin:25.4mm,footer:context{
    let start=query(<lpp-main>).at(0,default:none)
    if start!=none and here().page()>=start.location().page(){align(center,counter(page).display("1"))}
  })
  set text(font:fnt,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:fnt,bold:false,a:left,sticky:false,space:6pt)=if has(c){
    block(width:100%,sticky:sticky,above:space,below:space,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt-size),spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  if cover{
    row(meta.title,size:18pt,font:if en{latin-serif}else{zh-strong},bold:true,a:center,sticky:true)
    row(if en{[Author information]}else{[作者信息]},size:14pt,bold:true,a:center,sticky:true)
    for a in authors{
      let name=a.at("name",default:"")
      let english=a.at("name_en",default:"")
      let affiliations=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let mail=a.at("email",default:"")
      row([#name#if has(english) and english!=name{h(.5em);[(#english)]}],bold:true,sticky:true,space:4pt)
      if affiliations.len()>0{row(affiliations.join("；"),space:3pt)}
      if has(mail){row([E-mail: #mail],space:3pt)}
    }
    if has(p("author_bio")){row([#if en{[Author biography: ]}else{[作者简介：]}#p("author_bio")])}
    if has(p("contact")){row([#if en{[Correspondence: ]}else{[通信地址：]}#p("contact")])}
    pagebreak()
    counter(page).update(1)
  }
  [#metadata(none) <lpp-main>]
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:e=>context{
    let fund=query(<lpp-funding>).at(0,default:none)
    if fund!=none and e.note.location()==fund.location(){e}
  }
  show footnote.entry:set text(size:10.5pt,font:fnt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let funded=not meta.is_blind and has(p("funding"))
  let cn-title=if en{p("title_zh")}else{meta.title}
  let en-title=if en{meta.title}else{p("title_en")}
  let primary=s("abstract")
  let english=s("abstract-en")
  let abs-zh=if en and not has(english){none}else{primary}
  let abs-en=if en and not has(english){primary}else{english}
  let kw-zh=if en and meta.keywords_en_list.len()==0{()}else{meta.keywords_list}
  let kw-en=if en and meta.keywords_en_list.len()==0{meta.keywords_list}else{meta.keywords_en_list}
  let fund-note()=if funded{[#footnote(numbering:_=>"*",[#if en{[Research funding: ]}else{[基金项目：]}#p("funding")]) <lpp-funding>]}
  if has(cn-title){
    row([#cn-title#fund-note()],size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
    if has(abs-zh){row([#strong[提 要　]#abs-zh],font:zh-serif)}
    if kw-zh.len()>0{row([#strong[关键词　]#kw-zh.join("；")],font:zh-serif)}
  }
  if has(en-title){
    row([#en-title#if not has(cn-title){fund-note()}],size:15pt,font:latin-serif,bold:true,a:center,sticky:true)
    if has(abs-en){row([#strong[Abstract　]#abs-en],font:latin-serif)}
    if kw-en.len()>0{row([#strong[Keywords　]#kw-en.join("; ")],font:latin-serif)}
  }else if has(abs-en){row([#strong[Abstract　]#abs-en],font:latin-serif)}
  let heading-number(..nums)={
    let n=nums.pos()
    if en{numbering("1.1",..n)}
    else if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  }
  set heading(numbering:heading-number)
  show heading:set text(font:if en{latin-serif}else{zh-strong},size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(if en{left}else{center})
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:10.5pt,font:fnt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:fnt,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Eq.]}else{[式]},number-align:right)
  let circle(n)=if n<=20 and n>0{str.from-unicode(0x245f+n)}else if n<=35 and n>20{str.from-unicode(0x3251+n - 21)}else if n<=50 and n>35{str.from-unicode(0x32b1+n - 36)}else{str(n)}
  let target(n)=label("lpp-endnote-"+str(n))
  {
    if funded{counter(footnote).update(0)}
    set footnote(numbering:circle)
    show footnote:f=>context{
      let n=counter(footnote).at(f.location()).first()
      super(link(target(n),circle(n)))
    }
    if has(s("body")){s("body")}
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
    if has(s("appendix")){ render-appendix(s("appendix")) }
    if not meta.is_blind and has(s("acknowledgements")){
      row(if en{[Acknowledgements]}else{[致谢]},bold:true,sticky:true)
      s("acknowledgements")
    }
  }
  context{
    let fund=query(<lpp-funding>).at(0,default:none)
    let notes=query(footnote).filter(f=>fund==none or f.location()!=fund.location())
    if notes.len()>0{
      row(if en{[Notes]}else{[注释]},bold:true,a:center,sticky:true)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,breakable:true,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
          [#circle(n)#target(n) #f.body]
        })
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    row(if en{[References]}else{[参考文献]},bold:true,a:center,sticky:true)
    let manual=slots.at("bib_manual",default:none)
    if has(manual){render-bib(manual,size:10.5pt,leading:5pt,hanging-indent:2em)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(mode:"hanging",entries:slots.bib_entries),size:10.5pt,leading:5pt,hanging-indent:2em)
    }else{
      let refs=slots.at("bib_entries",default:())
      if refs.len()>0{
        let sorted=refs.filter(e=>e.lang=="zh").sorted(key:e=>e.at("order",default:e.index))+refs.filter(e=>e.lang!="zh").sorted(key:e=>e.at("order",default:e.index))
        render-bib(oni-bib-default(mode:"hanging",entries:sorted),size:10.5pt,leading:5pt,hanging-indent:2em)
      }
    }
  }
}
