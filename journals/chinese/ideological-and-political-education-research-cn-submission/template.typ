#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors.slice(0,calc.min(2,meta.authors.len()))}
  let first-units(a)=a.affiliation_list.slice(0,calc.min(1,a.affiliation_list.len()))
  let affiliations=authors.map(a=>first-units(a)).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let unit-en(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let indices=first-units(a).map(u=>u.name).filter(u=>u in units and (not en or unit-en(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if filled(n){[#n#if indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  show footnote.entry:_=>[]
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  set page(paper:"a4",margin:25mm,columns:1,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:8.7pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    line(meta.title,size:18pt,font:zh-strong,bold:true,a:center,space:12pt,sticky:true)
    line(author-names(),size:12pt,a:center,sticky:true)
    if units.len()>0 {
      for (i,u) in units.enumerate(){line([#str(i+1) #u],size:12pt,a:center,space:4pt,sticky:true)}
    }
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘　要：]#slot("abstract")],size:12pt)}
    if meta.keywords_list.len()>0 {line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:12pt)}
    if filled(field("clc")){line([中图分类号：#field("clc")],size:12pt)}

  }
  front
  if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,bold:true,a:center,space:7pt,sticky:true)}
  line(author-names(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:10.5pt,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  let note-label(n)=label("szjyyj-note-"+str(n))
  let note-number(n)=numbering("(1)",n)
  set footnote(numbering:note-number)
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),note-number(n)))
  }
  let hnum(..args)={
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("1.",n.last())}
    else if n.len()==3{numbering("（1）",n.last())}
    else{numbering("①",n.last())}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
  show heading:set block(sticky:true,above:4.5pt,below:4.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[：])
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if not meta.is_blind and filled(field("funding")){line([基金项目：#field("funding")],size:12pt)}
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
  if filled(slot("appendix")){
    let app-label = [附录]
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
  context {
    let notes=query(footnote)
    if notes.len()>0 or filled(slot("notes")){
      line([注释],font:zh-strong,bold:true,a:left,sticky:true)
      for n in notes {
        let i=counter(footnote).at(n.location()).first()
        block(width:100%,{
          set text(size:9pt)
          set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
          [#note-number(i)#note-label(i)#h(.4em)#n.body]
        })
      }
      if filled(slot("notes")){slot("notes")}
    }
  }
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献],font:zh-strong,bold:true,a:left,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
  } 
  if not meta.is_blind {
    if filled(field("author_bio")){line([作者简介：#field("author_bio")],size:12pt)}
  }
}
