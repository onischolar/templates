#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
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
      run.join()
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
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.caption
      v(4pt)
      p.body
    }else{
      p.body
      p.caption
    }
    if p.note!=none{p.note}
    p.footnotes
  })
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let unit-en(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or unit-en(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if filled(n){[#n#if units.len()>1 and indices.len()>0{super(indices.join(","))}]}
  }).filter(filled).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line-block(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:6pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  // Explanatory endnotes remain separate from numbered references.
  let note-label(n)=label("glxk-endnote-"+str(n))
  let mark(n)=if n<=50{numbering("①",n)}else{[(#n)]}
  set footnote(numbering:mark)
  set footnote.entry(separator:[],gap:0pt,clearance:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),mark(n)))
  }
  // Submission instructions require a separate information page.
  if not meta.is_blind and (authors.len()>0 or filled(field("funding")) or filled(field("author_bio")) or filled(field("correspondence"))){
    line-block(meta.title,size:15pt,bold:true,a:center,space:12pt,sticky:true)
    line-block(author-names(),size:12pt,a:center)
    if units.len()>0{line-block([（#addresses()）],a:center)}
    line-block(author-names(en:true),font:latin-serif,a:center)
    if units.any(u=>unit-en(u)!=none){line-block(addresses(en:true),font:latin-serif,a:center)}
    for a in authors{
      if filled(a.at("email",default:none)){line-block([#a.name：#a.email],size:9pt)}
    }
    if filled(field("funding")){line-block([#strong[基金项目：]#field("funding")],size:9pt)}
    if filled(field("author_bio")){line-block([#strong[作者简介：]#field("author_bio")],size:9pt)}
    if filled(field("correspondence")){line-block([#strong[通信信息：]#field("correspondence")],size:9pt)}
    if filled(slot("acknowledgements")){line-block([#strong[致谢：]#slot("acknowledgements")],size:9pt)}
    pagebreak()
  }
  line-block(meta.title,size:15pt,bold:true,a:center,space:12pt,sticky:true)
  if filled(slot("abstract")){line-block([#strong[摘　要：]#slot("abstract")],size:12pt)}
  if meta.keywords_list.len()>0{line-block([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  let codes=()
  if filled(field("clc")){codes.push([中图分类号：#field("clc")])}
  if filled(field("document_code")){codes.push([文献标识码：#field("document_code")])}
  if filled(field("article_number")){codes.push([文章编号：#field("article_number")])}
  if codes.len()>0{line-block(codes.join(h(2em)),size:9pt)}
  set heading(numbering:(..ns)=>{
    let p=ns.pos()
    let n=p.last()
    if p.len()==1{numbering("一、",n)}else if p.len()==2{numbering("（一）",n)}else if p.len()==3{numbering("1.",n)}else{numbering("（1）",n)}
  },supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(weight:"regular")
  show heading:set par(first-line-indent:(amount:2em,all:true),justify:false,leading:6pt,spacing:6pt)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if filled(slot("appendix")){render-appendix(slot("appendix"))}
  context{
    let notes=query(footnote)
    if notes.len()>0{
      line-block([注释：],font:zh-strong,bold:true,sticky:true)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:6pt,spacing:6pt)
          [#mark(n)#note-label(n) #f.body]
        })
      }
    }
  }
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line-block([参考文献：],font:zh-strong,bold:true,sticky:true)
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      let manual=slots.at("bib_manual",default:none)
      if manual!=none{manual}
      oni-bib-default(mode:"hanging",hanging-indent:1.5em,entries:slots.bib_entries,leading:6pt)
    }
  }
  if filled(field("title_en")){line-block(field("title_en"),font:latin-serif,size:15pt,bold:true,a:center,space:10pt,sticky:true)}
  if filled(slot("abstract-en")){line-block([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:9pt)}
  if meta.keywords_en_list.len()>0{line-block([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
}
