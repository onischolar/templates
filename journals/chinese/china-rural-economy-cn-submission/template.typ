#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering: (..args) => "附录" + numbering("1.1", ..args.pos()), supplement: [附录])
    show figure.where(kind: image): set figure(supplement: [附图], numbering: "1")
    show figure.where(kind: table): set figure(supplement: [附表], numbering: "1")
    set math.equation(numbering: n => "（A" + str(n) + "）", supplement: [式])
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    if not items.any(it => it.func() == heading and it.depth == 1) { heading[ ] }
    doc
  }
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let cn=zh-serif+latin-serif
  let head=zh-strong
  let a=if meta.is_blind{()}else{meta.authors}
  let size=12pt
  let pitch=(285mm - 33mm - 35mm)/33
  let style(body,size:10.5pt,font:cn,weight:"regular")=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    text(font:font,size:size,weight:weight,body)
  }))
  let inline-field(label,body,first:2em)=block(width:100%,{
    set par(first-line-indent:0pt)
    [#h(first)#text(font:head,label)#body]
  })
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(width:210mm,height:285mm,margin:(x:24mm,top:33mm,bottom:35mm),footer-descent:5.2mm,header-ascent:5.25mm,
    footer:context{
      let n=counter(page).get().first()
      align(if calc.rem(n,2)==1{right}else{left},text(font:latin-serif,size:9pt,"-"+str(n)+"-"))
    },
    header:context{
      counter(footnote).update(0)
      let n=counter(page).get().first()
      if n==1{
        if get("issue_header")!=""{align(right,text(font:cn,size:9pt,get("issue_header")))}
      }else{
        let short=if get("short_title")!=""{get("short_title")}else{meta.title}
        let prefix=if a.len()==0{""}else{a.first().name + (if a.len()>1{"等"}else{""}) + "　"}
        set par(justify:false,first-line-indent:0pt)
        align(center,text(font:head,size:10.5pt,prefix+short))
      }
    })
  set text(font:cn,size:size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - size,spacing:pitch - size,justify:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-fangsong+latin-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set heading(numbering:(..args)=>{
    let p=args.pos();let n=p.at(-1,default:0)
    if p.len()==1{numbering("一、",n)}else if p.len()==2{numbering("（一）",n)}
    else if p.len()==3{numbering("1.",n)}else{numbering("（1）",n)}
  })
  show heading.where(level:2):set par(first-line-indent:(amount:2em,all:true),leading:pitch - size,spacing:pitch - size)
  show heading.where(level:4):set par(first-line-indent:(amount:2em,all:true),leading:pitch - size,spacing:pitch - size)
  show heading:set block(above:7pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(font:head,size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt,leading:14pt,spacing:14pt)
  show heading.where(level:1):set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(font:head,size:12pt)
  show heading.where(level:2):it=>pad(left:24pt,it)
  show heading.where(level:3):set text(font:zh-kai+latin-serif,size:12pt)
  show heading.where(level:3):it=>context {
    let n=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    [#text(font:zh-kai+latin-serif,size:12pt)[#n#it.body。]#h(.5em)]
  }
  set math.equation(numbering:"（1）",number-align:right)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(font:head,size:9pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):it=>{
    show figure.caption:c=>context{
      let number=h(2em)+c.supplement+h(.35em)+counter(figure.where(kind:table)).display()
      grid(columns:(auto,1fr,auto),number,align(center,c.body),hide(number))
    }
    it
  }
  set table(stroke:(x:.5pt,y:.5pt),inset:(x:3pt,y:3.44pt),align:center)
  show table:set text(size:9pt,top-edge:1em,bottom-edge:0pt)
  show table:t=>{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,stroke:(x:.5pt,y:.5pt),inset:(x:3pt,y:3.44pt),
        table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1.5pt)))
    }else{t}
  }
  let units-for(x)=x.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let units=a.map(units-for).flatten().dedup()
  let author-notes=if meta.is_blind{""}else{get("author_notice")}
  let fund=if meta.is_blind{""}else{get("funding")}
  style(meta.title,size:18pt,font:head,weight:"bold")
  if get("subtitle")!=""{v(7pt);style([——#get("subtitle")],size:15pt,font:head,weight:"bold")}
  if a.len()>0{
    v(8pt)
    let note=if author-notes!=""{author-notes}else{
      let main=a.map(x=>{
        let u=units-for(x).dedup().map(u=>str(units.position(z=>z==u)+1))
        [#x.name#if u.len()>0{super(u.join(","))}]
      }).join("、")
      [#main#if units.len()>0{[；#units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join("；")]}]
    }
    style([#a.map(x=>x.name).join("　　")#footnote(numbering:_=>[],{
      if fund!=""{block([#text(font:head,"[资助项目]") #fund])}
      block([#text(font:head,"[作者信息]") #note])
    })],size:14pt,font:zh-kai+latin-serif)
    counter(footnote).update(0)
  }
  {
    set text(font:zh-kai+latin-serif)
    if "abstract" in slots{v(8pt);inline-field([摘要：],slots.abstract)}
    if meta.keywords_list.len()>0{inline-field([关键词：],meta.keywords_list.join("　"))}
    if get("clc")!=""{inline-field([中图分类号：],[#get("clc")#h(2em)#text(font:head)[文献标识码：]A])}
    else{inline-field([文献标识码：],[A])}
  }
  if "graphical-abstract" in slots{slots.at("graphical-abstract")}
  oni-run-in-headings(slots.at("body",default:[]),levels:(3,))
  if "appendix" in slots{render-appendix(slots.appendix)}
  if not meta.is_blind and "acknowledgements" in slots{heading(numbering:none)[致谢];slots.acknowledgements}
  let bib=slots.at("bib_entries",default:())
  if slots.at("bibliography",default:none) not in (none,[]){
    heading(numbering:none)[参考文献]
    {set text(font:cn,size:9pt);set par(first-line-indent:2em,leading:3pt,spacing:3pt);slots.at("bib_manual",default:none)}
    for e in bib{
      block(width:100%,{
        set text(font:cn,size:9pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        [#h(2em)#e.body]
      })
    }
  }
  if get("title_en")!="" or "abstract-en" in slots{
    pagebreak(weak:true)
    if get("title_en")!=""{style([#get("title_en")#if get("subtitle_en")!=""{[: #get("subtitle_en")]}],size:14pt,font:latin-serif,weight:"bold")}
    let en=a.filter(x=>x.at("name_en",default:"")!="")
    if en.len()>0{v(5pt);style(en.map(x=>{
      let n=units-for(x).dedup().map(u=>str(units.position(z=>z==u)+1))
      [#x.name_en#if n.len()>0{super(n.join(","))}]
    }).join("　"),size:12pt,font:latin-serif)}
    let en-units=units.map(u=>a.map(x=>x.at("affiliation_list",default:())).flatten().filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).find(x=>x!=""))
    let translated=if meta.is_blind{()}else if get("affiliations_en")!=""{get("affiliations_en").split(regex("[;；]")).filter(x=>x!="").dedup()}else if en-units.any(x=>x!=none){units.zip(en-units).map(((u,v))=>if v==none{u}else{v})}else{()}
    if translated.len()>0{
      style(translated.enumerate().map(((i,u))=>[#str(i+1). #u]).join("; "),size:9pt,font:latin-serif)
    }
    {
      set text(font:latin-serif,size:9pt,lang:"en")
      set par(leading:3pt,spacing:3pt)
      let enfield(name,body)=block(width:100%,{
        set par(first-line-indent:0pt)
        [#h(2em)#strong(name) #body]
      })
      if "abstract-en" in slots{v(6pt);enfield([Summary:],slots.at("abstract-en"))}
      if meta.at("keywords_en_list",default:()).len()>0{enfield([Keywords:],meta.keywords_en_list.join("; "))}
      if get("jel")!=""{enfield([JEL Classification:],get("jel"))}
    }
    if get("editor")!=""{align(right,text(font:zh-kai+latin-serif,size:10.5pt,[（责任编辑：#get("editor")）]))}
  }
}
