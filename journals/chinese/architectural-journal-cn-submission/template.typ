#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures.with(layout:p=>{
    let captions={p.words;block(width:100%,align(left,p.captions),sticky:p.above)}
    if p.above{captions;p.body}else{p.body;captions}
    if p.note!=none{block(width:100%,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let cor(a)=has(get("corresponding_index")) and str(authors.position(x=>x==a)+1)==str(get("corresponding_index"))
  let notes=()
  if not meta.is_blind{
    for a in authors{
      let units=a.affiliation_list.map(u=>u.name).filter(has)
      if units.len()>0 or has(a.at("email",default:none)){
        notes.push([#a.name#if units.len()>0{[：#units.join("；")]} #if has(a.at("email",default:none)){a.email}])
      }
    }
    if has(get("funding")){notes.push([基金项目：#get("funding")])}
    if has(get("author_bio")){notes.push([作者简介：#get("author_bio")])}
    if has(get("contact")){notes.push([联系方式：#get("contact")])}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(gap:3pt,clearance:9pt,separator:line(length:100%,stroke:.4pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let row(c,fs:10.5pt,face:zh-sans,weight:"regular")=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    align(left,c)
  })
  row(meta.title,fs:22pt,face:zh-strong,weight:"bold")
  if has(get("title_en")){row(get("title_en"),face:latin-sans,fs:12pt)}
  if authors.len()>0{
    v(4pt)
    row([
      #authors.map(a=>[#a.name#if cor(a){text(size:9pt)[（通讯作者）]}]).join([　])
      #if notes.len()>0{footnote(numbering:n=>[],notes.join(linebreak()))}
    ],fs:12pt)
    let ea=authors.filter(a=>has(a.at("name_en",default:"")))
    if ea.len()>0{row(ea.map(a=>a.name_en).join(", "),face:latin-sans)}
  }
  counter(footnote).update(0)
  if has(slot("abstract")){row([#strong[摘　要/] #slot("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词/] #meta.keywords_list.join("；")])}
  if has(slot("abstract-en")){row([#strong[ABSTRACT/] #slot("abstract-en")],face:latin-sans)}
  if meta.keywords_en_list.len()>0{row([#strong[KEY WORDS/] #meta.keywords_en_list.join("; ")],face:latin-sans)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,weight:"bold",size:10.5pt)
  show heading.where(level:1):set text(size:12pt,top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:h=>align(left,h)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  show figure.caption.where(kind:image):c=>block(width:100%,align(left,if c.numbering==none{c.body}else{[#c.counter.display(c.numbering)#c.separator#c.body]}))
  show figure:set block(above:6pt,below:6pt)
  set table(stroke:.35pt,align:left+top)
  show table.cell:set text(font:zh-sans,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(slot("appendix")){render-appendix(slot("appendix"), bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")])}
  if has(slot("bib_manual")) and not has(slot("bibliography")){heading(numbering:none)[参考文献];slot("bib_manual")}
  else if has(slot("bibliography")){
    heading(numbering:none)[参考文献]
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:2em)
  }
  if has(get("figure_sources")){
    heading(numbering:none)[图表来源]
    row(get("figure_sources"),fs:9pt)
  }
}
