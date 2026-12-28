#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      show heading.where(level:3): h=>context [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body　]
      oni-run-in-headings(run.join(),levels:(3,))
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let sl(k)=slots.at(k,default:[])
  let roman=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let people=if meta.is_blind{()}else{meta.authors}
  let au-units(a)=a.affiliation_list.map(u=>u.name).filter(x=>x!="").dedup()
  let registry=people.map(a=>a.affiliation_list).flatten()
  let units=people.map(au-units).flatten().dedup()
  let english-unit(u,fallback)={let a=registry.find(x=>x.name==u and x.at("name_en",default:"")!="");if a==none{fallback}else{a.name_en}}
  let pitch=31.2pt
  let body-leading=pitch - 10.5pt
  let mid(body,size,font:roman,italic:false)=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:false)
    text(body,size:size,font:font,style:if italic{"italic"}else{"normal"})
  }))
  let pair(label,value)=block(width:100%,{
    set par(first-line-indent:0pt,leading:body-leading,spacing:body-leading,justify:true)
    [#strong(label)#value]
  })
  let lab(a)=au-units(a).map(u=>str(units.position(x=>x==u)+1))
  let show-people(english:false)={
    let us=if english{
      units.enumerate().map(((i,u))=>english-unit(u,get("affiliations_en").split(regex("[;；]")).at(i,default:"")))
    }else{units}
    let match-units=us.len()==units.len() and us.len()>0
    let ps=if english{people.filter(a=>a.at("name_en",default:"")!="")}else{people}
    if ps.len()>0{
      mid(ps.map(a=>box([
        #if english{a.name_en}else{a.name}
        #if match-units and lab(a).len()>0{super(lab(a).join(","))}
      ])).join([，]),10.5pt,font:if english{latin-serif}else{roman},italic:english)
      if match-units and us.any(u=>u!=""){
        mid([（#us.enumerate().map(((i,u))=>if u!=""{[#str(i+1). #u]}).filter(x=>x!=none).join([；])）],10.5pt)
      }
    }
  }
  let dates=(("received",[收稿日期：]),("revised",[修回日期：]),("accepted",[录用日期：]))
  let foot-dates=dates.filter(((key,_))=>get(key)!="").map(((key,label))=>[#label#get(key)])
  let optional=(("funding",[基金项目：]),("bio",[作者简介：]),("correspondence",[通信作者：]))
  let foot-lines=optional.filter(((key,_))=>get(key)!="").map(((key,label))=>[#label#get(key)])
  let have-info=not meta.is_blind and (foot-dates.len()+foot-lines.len()>0)
  set footnote.entry(indent:0pt,gap:5pt,clearance:6pt)
  show footnote.entry:set text(font:roman,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,numbering:none)
  set text(font:roman,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:body-leading,spacing:body-leading,justify:true)
  mid([#meta.title#if have-info{
    footnote(numbering:_=>[],{
      if foot-dates.len()>0{foot-dates.join([　]);parbreak()}
      foot-lines.join(linebreak())
    })
  }],22pt)
  if have-info{counter(footnote).update(0)}
  if people.len()>0{v(8pt);show-people()}
  if sl("abstract")!=[]{v(10pt);pair([摘　要：],sl("abstract"))}
  if meta.keywords_list.len()>0{pair([关键词：],meta.keywords_list.join("；"))}
  if get("clc")!="" or get("document_code")!=""{
    pair([],{
      if get("clc")!=""{[#strong[中图分类号：]#get("clc")];h(2em)}
      if get("document_code")!=""{[#strong[文献标志码：]#get("document_code")]}
    })
  }
  if get("title_en")!=""{v(10pt);mid(get("title_en"),22pt,font:latin-serif)}
  if people.any(a=>a.at("name_en",default:"")!=""){v(5pt);show-people(english:true)}
  if sl("abstract-en")!=[]{v(6pt);pair([Abstract: ],sl("abstract-en"))}
  if meta.at("keywords_en_list",default:()).len()>0{pair([Keywords: ],meta.keywords_en_list.join("; "))}
  set heading(numbering:(..a)=>{
    let ns=a.pos()
    if ns.len()<=3{numbering("1.1",..ns)}else{numbering("（1）",ns.last())}
  })
  show heading:set text(font:hei,weight:"bold",size:10.5pt)
  show heading:set block(above:body-leading,below:body-leading,sticky:true)
  show heading.where(level:2):set block(inset:(left:18.75pt),sticky:true)
  show heading.where(level:3):set text(font:roman,weight:"regular")
  show heading.where(level:4):set text(font:roman,weight:"regular")
  let run-structure(b,omit-intro:false)={
    let seq=b.at("children",default:(b,))
    let intro=omit-intro
    let normal=()
    for x in seq {
      if x.func()==heading{
        let lv=x.at("level",default:x.at("depth",default:1))
        if intro and lv==1 and ([引言],[绪论],[导言]).contains(x.body){
          {set heading(numbering:none,outlined:false);show heading:_=>[];x}
        }else if intro and lv>1{
          {set heading(numbering:none);x}
        }else{
          intro=false
          normal.push(x)
        }
      }else if intro{x}else{normal.push(x)}
    }
    show heading.where(level:3): h=>context [#text(font:roman)[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]　]
    if normal.len()>0{oni-run-in-headings(normal.join(),levels:(3,))}
  }
  set figure(gap:7pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:roman,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  set math.equation(numbering:"（1）",number-align:right,supplement:[式])
  run-structure(slots.body,omit-intro:true)
  if sl("appendix")!=[]{render-appendix(sl("appendix"))}
  if not meta.is_blind and sl("acknowledgements")!=[]{heading(numbering:none)[致谢];sl("acknowledgements")}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[参考文献：]
    render-bib(slots.bibliography,size:9pt,leading:5pt,entry-spacing:5pt)
  }
}
