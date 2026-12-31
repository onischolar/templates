#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let web=g("edition",d:"print")=="web"
  let review=g("manuscript_type",d:"feature")=="review"
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let author-line=people.map(a=>a.name).filter(has).join(", ")
  let fonts=if web{latin-sans}else{latin-serif}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:1.25in,y:1in),numbering:"1",number-align:top+right)
  set text(font:fonts,size:12pt,fill:black,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US")
  let lead=1.8pt
  let gap=if web{15.6pt}else{lead}
  set par(first-line-indent:(amount:if web{0pt}else{12pt},all:true),leading:lead,spacing:gap,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,style:"normal",weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(weight:"regular",style:"normal")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:gap)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:gap)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("cine-note").step()
    context{let n=counter("cine-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<cine-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  if has(meta.title){block(width:100%,below:6pt,sticky:true,meta.title)}
  if not review and has(author-line){block(width:100%,below:6pt,author-line)}
  if present("credits"){
    block(width:100%,below:6pt,{
      set par(first-line-indent:0pt,leading:lead,spacing:gap)
      show strong:x=>x.body
      show emph:x=>x.body
      s("credits")
    })
  }
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
  if review and has(author-line){
    let b=s("body")
    if has(b){
      b
      let words=author-line.split(" ")
      [ #box([—#words.first()])#if words.len()>1{[ #words.slice(1).join(" ")]}]
    }else{block([—#author-line])}
  }else{s("body")}
  s("figures")
  s("tables")
  if present("appendix"){{
    set heading(numbering:(..nums)=>if nums.pos().len()==1{[Appendix #numbering("A",nums.pos().first())]}else{numbering("A.1",..nums.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}
  if named{section("Acknowledgments","acknowledgements");section("Funding","funding");section("Author note","author-note")}
  context{
    let entries=query(selector(<cine-note>).before(here()))
    if entries.len()>0 or present("notes"){
      heading[Notes]
      for e in entries {block(width:100%,[#super(str(e.value.n)) #e.value.body])}
      s("notes")
    }
  }
  if present("bib_manual"){
    heading[Bibliography]
    s("bib_manual")
  }
  section("Supplementary material","supplement")
}
