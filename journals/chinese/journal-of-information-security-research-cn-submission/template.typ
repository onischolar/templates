#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],())
  let units=records.map(x=>x.name).filter(has).dedup()
  let sz=10.5pt
  let pitch=16pt
  let lead=pitch - sz
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:sz,lang:"zh",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:sz,p:pitch,font:zh-serif,weight:"regular",pos:left,
      above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,p - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:pos==left)
      align(pos,c)
    })
  }
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(i=>i!=none).dedup()
    [#name#if ids.len()>0{super(ids.map(i=>str(i+1)).join(","))}]
  }).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().map(((i,n))=>{
    let rec=records.find(x=>x.name==n and has(x.at("name_en",default:"")))
    let txt=if not en{n}else if rec!=none{rec.name_en}else{""}
    if has(txt){[#super(str(i+1))（#txt）]}
  }).filter(has).join(linebreak())
  row(meta.title,size:18pt,p:24pt,font:zh-strong,weight:"bold",pos:center,below:7pt,sticky:true)
  if authors.len()>0{
    row(names(),size:12pt,p:18pt,pos:center,below:4pt)
    if has(address()){row(address(),size:10.5pt,pos:center,below:4pt)}
    let first=authors.first().at("email",default:"")
    if has(first){row([（#first）],pos:center,below:6pt)}
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],above:pitch/2)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(g("classification")){row([中图法分类号：#g("classification")])}
  if has(g("title_en")){row(g("title_en"),font:latin-serif,size:15pt,p:21pt,pos:center,weight:"bold",above:9pt,below:6pt,sticky:true)}
  if authors.len()>0 and has(names(en:true)){row(names(en:true),font:latin-serif,size:12pt,p:17pt,pos:center,below:4pt)}
  if authors.len()>0 and has(address(en:true)){row(address(en:true),font:latin-serif,size:10.5pt,pos:center,below:6pt)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,above:5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key Words:] #meta.keywords_en_list.join("; ")],font:latin-serif,below:8pt)}
  set heading(numbering:"1.1")
  show heading.where(level:1):h=>context{
    let first=query(heading.where(level:1)).first(default:none)
    if h.body==[引言] and first!=none and h.location()==first.location(){
      counter(heading).update(0)
      heading(level:1,numbering:none,outlined:false)[0 #h.body]
    }else{h}
  }
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:sz)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"（1）",number-align:right,supplement:[式])
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(s("body")){s("body")}
  if has(s("bibliography")){
    heading(numbering:none)[参考文献：]
    render-bib(s("bibliography"),size:10.5pt,leading:5.5pt,hanging-indent:24pt)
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
    show math.equation.where(block: true): set math.equation(numbering: n => [（#app-item-number(n)）])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if named{
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")],above:pitch/2)}
    if has(g("funding")){row([基金项目：#g("funding")],above:pitch)}
    if has(g("corresponding_author")){row([通信作者：#g("corresponding_author")])}
    else{
      let contacts=authors.filter(a=>a.at("corresponding",default:false) or a.at("is_corresponding",default:false))
        .map(a=>if has(a.at("email",default:"")){a.name+"（"+a.email+"）"}else{a.name})
      if contacts.len()>0{row([通信作者：#contacts.join("；")])}
    }
    if has(s("biography")){row([作者简介：#s("biography")])}
  }
}
