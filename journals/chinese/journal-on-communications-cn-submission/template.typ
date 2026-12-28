#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let val(k)=meta.at(k,default:"")
  let has(k)=k in slots and slots.at(k)!=[]
  let people=if blind{()}else{meta.authors}
  let cn=[通#h(.55em)信#h(.55em)学#h(.55em)报]
  let en=[Journal on Communications]
  let hei=latin-serif.slice(0,-2)+zh-sans
  let fmt(x,n:10.5pt,f:zh-serif,b:false)=text([#x],font:f,size:n,weight:if b{"bold"}else{"regular"})
  let middle(x)=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
    x
  })
  let note(x)=block(width:100%,{
    set align(left)
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:true)
    fmt(x,n:9pt)
  })
  let registry=meta.at("affiliations",default:())
  let known=registry.map(a=>if repr(a).starts-with("\""){a}else{a.at("name",default:"")}).filter(x=>x!="")
  let split-units(x)=if x==""{()}else if x in known{(x,)}else{
    let f=known.sorted(key:y=> -y.len()).find(y=>x.starts-with(y+", "))
    if f==none{x.split("\n").filter(y=>y!="")}else{(f,)+split-units(x.slice(f.len()+2))}
  }
  let units-for(a)=split-units(a.at("affiliation",default:""))
  let units=people.map(units-for).flatten().dedup()
  let labels(u)=if units.len()>1{str(units.position(x=>x==u)+1)+". "}else{""}
  let english(a)={
    let s=a.at("name_en",default:"").split(" ")
    if s==("",){""}else if s.len()==1{s.first()}else{upper(s.first())+" "+s.slice(1).join(" ")}
  }
  let authors(e:false)={
    let aa=people.filter(a=>not e or english(a)!="")
    if aa.len()>0{middle(fmt(aa.map(a=>{
      let numbered=units-for(a).map(x=>str(units.position(y=>x==y)+1))
      [#(if e{english(a)}else{a.name})#if units.len()>1 and numbered.len()>0{super(numbered.join(","))}]
    }).join(if e{[, ]}else{[，]}),f:if e{latin-serif}else{zh-kai}))}
    let localized=units.map(u=>{
      if not e{labels(u)+u}else{
        let r=registry.find(a=>not repr(a).starts-with("\"") and a.at("name",default:"")==u)
        let via=people.find(a=>units-for(a)==(u,) and a.at("affiliation_en",default:"")!="")
        let y=if r!=none and r.at("name_en",default:"")!=""{r.name_en}else if via!=none{via.affiliation_en}else{""}
        if y==""{""}else{labels(u)+y}
      }
    }).filter(y=>y!="")
    if localized.len()>0{
      v(2pt)
      middle(fmt(if e{localized.join(linebreak())}else{[（#localized.join("；")）]},n:7.5pt,f:if e{latin-serif}else{zh-serif}))
    }
  }
  let header=context{
    let pg=here().page()
    let author=people.first(default:none)
    let caption=if pg==1{cn}else if calc.even(pg){cn}
      else if author==none{meta.title}else{[ #author.name#if people.len()>1{[等]}：#meta.title]}
    middle(fmt(caption,n:if pg==1{9pt}else{7.5pt},f:hei))
    if pg==1{middle(fmt(en,n:7.5pt,f:latin-serif))}
    v(if pg==1{.5pt}else{1pt});line(length:100%,stroke:.5pt)
  }
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:20mm,y:24mm),header:header,header-ascent:1.2mm,footer:none,columns:2)
  set columns(gutter:7.5mm)
  set text(font:zh-serif,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:2em,justify:true,leading:5.1pt,spacing:5.1pt)
  let title(x,e:false)=block(width:100%,sticky:true,above:18pt,below:10pt,middle(fmt(x,n:16pt,f:if e{latin-serif}else{hei},b:true)))
  place(top+center,scope:"parent",float:true,clearance:5pt,block(width:100%,{
  v(23pt);title(meta.title)
  if people.len()>0{authors();v(8pt)}
  if has("abstract"){note([#fmt([摘　要：],n:9pt,f:hei,b:true)#slots.abstract])}
  if meta.keywords_list.len()>0{note([#fmt([关键词：],n:9pt,f:hei,b:true)#meta.keywords_list.join("；")])}
  for (k,label) in (("classification",[中图分类号：]),("document_code",[文献标志码：]),("doi",[doi: ])){
    if val(k)!=""{note([#fmt(label,n:9pt,f:hei,b:true)#val(k)])}
  }
  if val("title_en")!=""{title(val("title_en"),e:true)}
  if people.len()>0{authors(e:true);v(3pt)}
  if has("abstract-en"){note([#strong[Abstract: ]#slots.at("abstract-en")])}
  if meta.keywords_en_list.len()>0{note([#strong[Keywords: ]#meta.keywords_en_list.join(", ")])}
  if not blind{
    let corr=people.find(a=>a.at("corresponding",default:false)==true)
    let dates=(("received",[收稿日期：]),("revised",[修回日期：])).filter(((k,l))=>val(k)!="")
    if dates.len()>0{note(dates.map(((k,l))=>[#l#val(k)]).join([；]))}
    if corr!=none and corr!=people.first() and corr.at("email",default:"")!=""{note([通信作者：#corr.name，#corr.email])}
    if val("funding")!=""{note([基金项目：#val("funding")])}
    if val("funding_en")!=""{note([Foundation Items: #val("funding_en")])}
  }
  }))
  let first-primary(node) = {
    if node.func() == heading and node.at("depth", default: 1) == 1 { node }
    else if node.has("children") {
      node.children.map(first-primary).find(x => x != none)
    }
    else if node.has("body") { first-primary(node.body) }
    else { none }
  }
  let first-raw-heading = first-primary(slots.at("body", default: []))
  let hn(..xs)={
    let ns=xs.pos()
    let k=if first-raw-heading!=none and first-raw-heading.body==[引言]{ns.first()-1}else{ns.first()}
    let ls=(k,)+ns.slice(1)
    ls.map(str).join(".")
  }
  set heading(numbering:hn)
  show heading:it=>{
    let level=it.level
    set par(first-line-indent:0pt,justify:false)
    block(sticky:true,above:if level==1{11pt}else{6pt},below:4pt,
      fmt([#if it.numbering!=none{context { numbering(it.numbering,..counter(heading).at(it.location())); h(.75em) }}#it.body],
        n:if level==1{12pt}else{10.5pt},f:if level < 3{hei}else{zh-kai},b:level <= 2))
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let im=figure.where(kind:image)
  let tb=figure.where(kind:table)
  show im:set figure(supplement:[图])
  show tb:set figure(supplement:[表])
  show tb:set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  set figure.caption(separator:h(.65em))
  show im:f=>{
    set block(breakable:false)
    f
  }
  set table(stroke:none,inset:(x:1.8pt,y:2.3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt)
  show tb:f=>{
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let n=t.columns.len()
        table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
    }
    f
  }
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  v(6pt)
  {
    slots.body
    if not blind and has("acknowledgements"){heading([致谢],numbering:none);slots.acknowledgements}
    if slots.bibliography!=none and slots.bibliography!=[]{
      heading([参考文献：],numbering:none)
      render-bib(slots.bibliography,size:8.5pt,leading:4pt,entry-spacing:1.5pt)
    }
    if has("appendix"){
      let app-label = [附录]
      let app = slots.appendix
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
    if not blind and has("biography"){
      heading([作者简介],numbering:none)
      show im:f=>f.body
      show image:x=>box(width:25mm,height:35mm,align(center+horizon,x))
      set text(size:9pt)
      slots.biography
    }
  }
}
