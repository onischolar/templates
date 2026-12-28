#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let en=meta.lang_code=="en"
  show: oni-figures.with(translated:if en{(image:[图],table:[表])}else{(image:[Fig.],table:[Table])})
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all-units.dedup(key:u=>u.name)
  let unit-en(u)=all-units.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,english:false)=a.affiliation_list.filter(u=>has(u.name) and (not english or en or unit-en(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(english:false)=authors.map(a=>{
    let n=if english{a.at("name_en",default:"")}else{a.name}
    if english and en and not has(n){n=a.name}
    if has(n){
      [#n#if units.len()>1 and ids(a,english:english).len()>0{super(ids(a,english:english).join(","))}
      #if a.at("corresponding",default:false){super("*")}]
    }
  }).filter(has).join(if english{[, ]}else{[，]})
  let aff(english:false)=units.enumerate().filter(((i,u))=>not english or en or unit-en(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if english and unit-en(u)!=none{unit-en(u).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let notes=()
  if authors.len()>0{
    if has(get("funding")){notes.push([#if en{[Funding: ]}else{[基金项目：]}#get("funding")])}
    if has(get("author_bio")){notes.push([#if en{[First author: ]}else{[第一作者：]}#get("author_bio")])}
    if has(get("corresponding")){notes.push([#if en{[Corresponding author: ]}else{[通信作者：]}#get("corresponding")])}
    for a in authors{if has(a.at("email",default:"")){notes.push([#a.name　E-mail: #a.email])}}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:30mm,top:25mm,bottom:25mm),numbering:"1",number-align:center+bottom)
  set text(font:if en{latin-serif}else{zh-serif},lang:if en{"en"}else{"zh"},size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set footnote.entry(separator:line(length:32%,stroke:.5pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let line(c,fs:12pt,face:zh-serif,where:left,weight:"regular",pitch:18pt,gap:6pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,justify:where==left,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs))
      align(where,c)
    })
  }
  let title(t,english:false,primary:false)=if has(t){
    line([#t#if primary and notes.len()>0{footnote(numbering:_=>"",notes.join(linebreak()))}],fs:if english{18pt}else{18pt},face:if english{latin-serif}else{zh-strong},where:center,weight:"bold",pitch:25pt,gap:7pt,sticky:true)
  }
  let author-line(english:false)={
    if has(names(english:english)){line(names(english:english),where:center,face:if english{latin-serif}else{zh-kai},sticky:has(aff(english:english)))}
    if has(aff(english:english)){line([(#aff(english:english))],where:center,face:if english{latin-serif}else{zh-serif},fs:10.5pt,pitch:15.75pt)}
  }
  let primary=slot("abstract")
  let secondary=slot("abstract-en")
  let chinese=if en and not has(secondary){none}else{primary}
  let english=if en and not has(secondary){primary}else{secondary}
  let kw-cn=if en and meta.keywords_en_list.len()==0{()}else{meta.keywords_list}
  let kw-en=if en and meta.keywords_en_list.len()==0{meta.keywords_list}else{meta.keywords_en_list}
  let abstract(english-side:false)=if english-side{
    if has(english){line([#strong[Abstract:] #english],face:latin-serif)}
    if kw-en.len()>0{line([#strong[Key words:] #kw-en.join("; ")],face:latin-serif,fs:10.5pt,pitch:15.75pt)}
  }else{
    if has(chinese){line([#text(font:zh-strong)[摘　要：]#chinese])}
    if kw-cn.len()>0{line([#text(font:zh-strong)[关键词：]#kw-cn.join("；")],fs:10.5pt,pitch:15.75pt)}
  }
  title(meta.title,english:en,primary:true)
  if notes.len()>0{counter(footnote).update(0)}
  author-line(english:en)
  abstract(english-side:en)
  if has(get("classification")) or has(get("document_code")){
    line([
      #if has(get("classification")){[中图分类号：#get("classification")　]}
      #if has(get("document_code")){[文献标志码：#get("document_code")]}
    ],fs:10.5pt,pitch:15.75pt)
  }
  let translated-title=if en{get("title_zh")}else{get("title_en")}
  title(translated-title,english:not en)
  if has(translated-title){author-line(english:not en)}
  abstract(english-side:not en)
  set heading(numbering:"1.1")
  show heading:set text(font:if en{latin-serif}else{zh-strong},size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:if en{latin-serif}else{zh-serif},size:10.5pt,top-edge:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){heading(numbering:none)[#if en{[Acknowledgements]}else{[致谢]}];slot("acknowledgements")}
  if has(slot("appendix")){
    let app-label = if en { [Appendix] } else { [附录] }
    let app = slot("appendix")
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
  if has(slot("bib_manual")) or has(slot("bibliography")){
    heading(numbering:none)[#if en{[References]}else{[参考文献]}]
    render-bib(slot("bibliography"),size:10.5pt,leading:7.6pt)
  }
}
