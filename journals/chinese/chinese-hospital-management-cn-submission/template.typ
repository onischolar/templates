#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let sl(k)=slots.at(k,default:none)
  let ok(c)=c not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(ok).dedup()
  let byline(a)={
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup().map(n=>units.position(x=>x == n)+1)
    [#a.name#if ids.len() > 0{super(ids.map(n=>numbering("①",n)).join(""))}]
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  let frame=(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set page(..frame,columns:2)
  set columns(gutter:5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",at:left,pitch:16pt,after:4pt)=block(width:100%,above:0pt,below:after,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:at == left)
    align(at,c)
  })
  let cn-abstract()={
    show regex("(目的|方法|结果|结论)[：: ]"): it=>text(font:zh-strong,weight:"bold",style:"italic",it)
    [#text(font:zh-strong)[摘　要] #sl("abstract")]
  }
  let en-abstract()={
    show regex("(Objective|Methods|Results|Conclusion|Conclusions)[：: ]"):it=>text(font:latin-sans,weight:"bold",style:"italic",it)
    [#strong[Abstract] #sl("abstract-en")]
  }
  let front()={
    row([#meta.title#if named and ok(get("funding")){super("*")}],size:14pt,font:zh-strong,weight:"bold",pitch:20pt,at:center,after:6pt)
    if au.len() > 0{row(au.map(byline).join(h(.8em)),font:zh-strong,weight:"bold",at:right)}
    if ok(sl("abstract")){row(cn-abstract())}
    if meta.keywords_list.len() > 0{row([#text(font:zh-strong)[关键词] #meta.keywords_list.join("　")])}
    let codes=()
    if ok(get("classification")){codes.push([#text(font:zh-strong)[中图分类号] #get("classification")])}
    if ok(get("document_code",d:"A")){codes.push([#text(font:zh-strong)[文献标志码] #get("document_code",d:"A")])}
    if ok(get("article_number")){codes.push([#text(font:zh-strong)[文章编号] #get("article_number")])}
    if codes.len() > 0{row(codes.join(h(1em)),size:9pt,pitch:14pt)}
    let en-authors=au.filter(a=>ok(a.at("name_en",default:"")))
    let en-names=en-authors.slice(0,calc.min(3,en-authors.len())).map(a=>a.name_en).join(", ")
    let en=[#if ok(get("title_en")){get("title_en")}#if en-authors.len() > 0{[/#en-names#if en-authors.len() > 3{[, et al.] }]}#if ok(get("publication_info")){[#text("//Chinese Hospital Management, ")#get("publication_info")]}]
    if ok(get("title_en")) or en-authors.len() > 0{row(en,font:latin-sans,size:10.5pt,weight:"bold",pitch:16pt)}
    if ok(sl("abstract-en")){row(en-abstract(),font:latin-sans)}
    if meta.keywords_en_list.len() > 0{row([#strong[Key words] #meta.keywords_en_list.join(", ")],font:latin-sans)}
    if au.len() > 0{
      let eu=au.first().at("affiliation_list",default:()).find(x=>ok(x.at("name_en",default:"")))
      if eu != none{
        let label=if au.len() == 1{[Author’s address]}else{[First-author’s address]}
        row([#strong(label) #eu.name_en],font:latin-sans)
      }
    }
    if named and ok(get("corresponding_en")){row([#strong[Corresponding author] #get("corresponding_en")],font:latin-sans)}
  }
  let notes=()
  if named{
    if ok(get("funding")){notes.push([#emph[\*基金项目：]#get("funding")])}
    for (i,n) in units.enumerate(){notes.push([#numbering("①",i+1) #n])}
    if ok(get("corresponding_info")){notes.push([通信作者：#get("corresponding_info")])}
    if ok(get("author_bio")){notes.push([作者简介：#get("author_bio")])}
  }
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len() < 4{numbering("1.1.1",..a)}
    else if a.len() == 4{numbering("（1）",a.last())}
    else{numbering("①",a.last())}
  })
  let num(it)=context numbering(it.numbering,..counter(heading).at(it.location()))
  show heading.where(level:1):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show heading.where(level:1):set block(above:5.5pt,below:5.5pt,sticky:true)
  show heading.where(level:2):set block(above:5.5pt,below:5.5pt,sticky:true)
  show heading.where(level:3):it=>text(font:zh-serif,weight:"regular")[#num(it) #it.body#h(1em)]
  show heading.where(level:4):it=>text(font:zh-serif,weight:"regular")[#num(it)#it.body#h(1em)]
  show heading.where(level:5):it=>text(font:zh-serif,weight:"regular")[#num(it)#it.body#h(1em)]
  set figure(numbering:"1")
  show figure:set block(above:5.5pt,below:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:7.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  set figure.caption(separator:h(1em))
  show table.cell:set text(size:7.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  context{
    let f=block(width:100%,front())
    let note=block(width:100%,notes.join(linebreak()))
    if measure(f,width:160mm).height+measure(note,width:160mm).height+28pt > 235mm{
      set page(..frame,columns:1)
      if notes.len() > 0{footnote(numbering:_=>[],note)}
      front()
    }else{
      place(top,scope:"parent",float:true,clearance:10pt,f)
      if notes.len() > 0{footnote(numbering:_=>[],note)}
    }
    oni-run-in-headings(sl("body"),levels:(3,4,5))
    if named and ok(sl("acknowledgements")){heading(numbering:none)[致谢];sl("acknowledgements")}
    if ok(sl("appendix")){
      let app-label = [附录]
      let app = sl("appendix")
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
      oni-run-in-headings(app,levels:(3,4,5))
    }
    if ok(sl("bibliography")){
      align(center,heading(numbering:none)[参考文献])
      render-bib(sl("bibliography"),size:9pt,leading:5pt,entry-spacing:5pt)
    }
  }
}
