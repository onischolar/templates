#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let named=not meta.at("is_blind",default:false)
  let aa=if named{meta.at("authors",default:())}else{()}
  let val(k)=meta.at(k,default:none)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in ("",none,[],())
  let field(k,v,font:zh-serif)=if has(v){
    set text(font:font,size:11pt,top-edge:11pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    [#strong(k)#h(.35em)#v]
  }
  let title(c,font:zh-sans,size:18pt)=if has(c) {
    block(sticky:true,below:8pt,{
      set par(first-line-indent:0pt,justify:false)
      text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:"bold",c)
    })
  }
  let tag(c)=block(sticky:true,above:11pt,below:6pt, {
    set par(first-line-indent:0pt,justify:false)
    text(font:zh-sans,size:13pt,weight:"bold",c)
  })
  let body-leading=6pt
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:24pt,all:true),leading:body-leading,spacing:body-leading,justify:true)
  let intro-body=( [引言], [引论], [绪论], [导言] )
  context {
  let first=query(heading.where(level:1)).at(0,default:none)
  let offset=if first!=none and first.body in intro-body{1}else{0}
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    numbering("1.1",ns.first()-offset,..ns.slice(1))
  })
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context{
    let step=text.size+par.leading
    if it.placement==none{block(above:step,below:step,it)}
    else{set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  set figure.caption(separator:h(.55em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set table(align:center,stroke:(x:none,y:.5pt),inset:(x:4pt,y:3pt))
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block

  if named and val("output")=="author-page"{
    title([作者及基金信息])
    field([题名：],meta.title)
    for a in aa{
      field([作者：],a.name)
      let af=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
      if af.len()>0{field([单位及部门：],af.map(x=>x.name).join("；"))}
      let email=a.at("email",default:"")
      if has(email){field([电子邮箱：],link("mailto:"+email,email),font:latin-serif)}
    }
    field([基金项目：],val("funding"))
    field([作者简介：],val("author_biography"))
    field([电话：],val("author_phone"))
  }else{
    title(meta.title)
    if aa.len()>0{field([],aa.map(a=>a.name).filter(has).join("　"))}
    field([摘要：],s("abstract"))
    field([关键词：],meta.at("keywords_list",default:()).join("；"))
    title(val("title_en"),font:latin-serif,size:15pt)
    if aa.len()>0{field([],aa.map(a=>a.at("name_en",default:"")).filter(has).join(", "),font:latin-serif)}
    field([Abstract:],s("abstract-en"),font:latin-serif)
    field([Keywords:],meta.at("keywords_en_list",default:()).join("; "),font:latin-serif)
    if named{field([基金项目：],val("funding"))}
    v(8pt)
    s("body")
    let refs=slots.at("bib_entries",default:())
    if refs.len()>0 or has(s("bibliography")){
      tag([参考文献])
      let manual-bib=slots.at("bib_manual", default: none)
      if has(manual-bib){manual-bib}
      if slots.at("bib_entries",default:()).any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:1.8em,leading:5pt,entry-spacing:5pt)
      }else{
        if refs.len()>0{
          let order(e)=e.at("order",default:e.index)
          let non-zh=refs.filter(e=>e.at("lang",default:"")!="zh").sorted(key:order)
          let zh=refs.filter(e=>e.at("lang",default:"")=="zh").sorted(key:order)
          oni-bib-default(mode:"hanging",entries:non-zh+zh,hanging-indent:1.8em,leading:5pt,entry-spacing:5pt)
        }
      }
    }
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
    if named and has(s("acknowledgements")){tag([致谢]);s("acknowledgements")}
  }
  }
}
