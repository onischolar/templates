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
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=12pt
  let pitch=19pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"· 1 ·",number-align:center+bottom)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let centered(c,font:zh-sans,size:12pt,weight:"regular",gap:lead)=block(
    width:100%,above:gap,below:gap,sticky:true,align(center,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
      c
    })
  )
  let field(label,c)=if c not in (none,"",[]){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      [#text(font:zh-sans)[#label]#c]
    })
  }
  let english(info:false)={
    set text(font:latin-serif,size:11pt,top-edge:11pt,bottom-edge:0pt)
    set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
    if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:14pt,weight:"bold")}
    if info{
      let en=authors.map(a=>a.at("name_en",default:"")).filter(n=>n not in (none,""))
      if en.len()>0{centered(en.join(", "),font:latin-serif,size:11pt)}
    }
    if has("abstract-en"){[#strong[Abstract:] #s("abstract-en")];parbreak()}
    if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join("; ")]}
  }
  let chinese={
    block(width:100%,above:lead,below:pitch,pad(x:18pt,{
      set text(font:zh-kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
      if has("abstract"){[#text(font:zh-sans)[摘　要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")];parbreak()}
      if g("classification")!="" or g("document_code")!=""{
        if g("classification")!=""{[#text(font:zh-sans)[中图分类号：]#g("classification")#h(1em)]}
        if g("document_code")!=""{[#text(font:zh-sans)[文献标识码：]#g("document_code")]}
      }
    }))
  }
  if not meta.is_blind and (authors.len()>0 or g("funding")!="" or g("author_bio")!="" or g("contact")!=""){
    centered([论文信息页],size:14pt,weight:"bold",gap:pitch)
    centered(meta.title,size:20pt,weight:"bold")
    field([作者：],authors.map(a=>a.name).join("　"))
    let u=authors.map(a=>{
      let names=a.affiliation_list.map(u=>u.name).filter(n=>n not in (none,"")).dedup()
      if names.len()>0{[#a.name：#names.join("；")]}
    }).filter(x=>x!=none)
    if u.len()>0{field([作者单位：],u.join(linebreak()))}
    field([作者简介：],g("author_bio"))
    field([通讯作者：],g("corresponding_author"))
    let mails=authors.filter(a=>a.at("email",default:"") not in (none,"")).map(a=>[#a.name：#a.email])
    if mails.len()>0{field([邮箱：],mails.join("；"))}
    field([联系方式：],g("contact"))
    field([基金项目：],g("funding"))
    if has("acknowledgements"){field([致谢：],s("acknowledgements"))}
    chinese
    english(info:true)
    pagebreak(weak:true)
  }
  centered(meta.title,size:20pt,weight:"bold",gap:pitch)
  chinese
  let section(..n)={
    let p=n.pos()
    let x=p.last()
    if p.len()==1{[#numbering("一",x)、]}
    else if p.len()==2{[（#numbering("一",x)）]}
    else if p.len()==3{[#x. ]}
    else{[（#x）]}
  }
  set heading(numbering:section)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{if h.supplement==[附录]{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}else{section(..counter(heading).at(h.location()))}}
    block(width:100%,sticky:true,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      pad(left:2em,text(font:if h.level==1{zh-sans}else{zh-serif},
        size:size,[#n#h.body]))
    })
  }
  let c=counter(footnote)
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:table):f=>context{
    let kids=f.body.fields().at("children",default:(f.body,))
    let t=kids.first()
    if f.caption==none or t.func()!=table{f}else{
      let tfields=t.fields()
      let children=tfields.remove("children")
      let header=children.first()
      if header.func()!=table.header{f}else{
        let hfields=header.fields()
        let cells=hfields.remove("children").map(cell=>{
          if cell.func()==table.cell{
            let cf=cell.fields()
            let body=cf.remove("body")
            cf.insert("stroke",(top:.4pt,bottom:.4pt,left:none,right:none))
            table.cell(..cf,body)
          }else{table.cell(stroke:(top:.4pt,bottom:.4pt,left:none,right:none),cell)}
        })
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let anchor=label("fer-table-start-"+str(no))
        let continuation=context{
          let first=query(anchor).at(0,default:none)
          if first!=none and here().page()>first.location().page(){
            block(width:100%,align(left,text(font:zh-serif,size:9pt)[续表#no]))
            v(4pt,weak:false)
          }
        }
        let replacement=table(..tfields,table.header(..hfields,
          table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,continuation),..cells),..children.slice(1))
        block(width:100%,breakable:true,{
          block(sticky:true,{[#metadata(none)#anchor];f.caption})
          replacement
          kids.slice(1).join()
        })
      }
    }
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){render-appendix(s("appendix"))}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:9pt)[参考文献：])
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{english()}
}
