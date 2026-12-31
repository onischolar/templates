#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Brill",)+latin-serif,size:12pt,lang:meta.lang_code,region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:55.2pt,below:27.6pt,sticky:true)
  show heading.where(level:2):set block(above:27.6pt,below:0pt)
  show heading.where(level:3):set block(above:27.6pt,below:0pt)
  show heading.where(level:4):set block(above:27.6pt,below:0pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none)[Bibliography]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(strong(a.name))
      for u in a.affiliation_list.map(u=>u.name).filter(has).dedup(){block(u)}
      for k in ("address","email","orcid","present_address","note"){
        if has(a.at(k,default:"")){block(if k=="present_address"{[Present address: #a.at(k)]}else{a.at(k)})}
      }
    }
  }
  let abstract()={
    if present("abstract"){block(sticky:true,strong[Abstract]);{set text(lang:"en");s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){ context {
    let save-h=counter(heading).get()
    let save-i=counter(figure.where(kind:image)).get()
    let save-t=counter(figure.where(kind:table)).get()
    let save-e=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c;parbreak()
    counter(heading).update(save-h)
    counter(figure.where(kind:image)).update(save-i)
    counter(figure.where(kind:table)).update(save-t)
    counter(math.equation).update(save-e)
  }}
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<eceu-fig>])
        if main{block(width:100%,[Insert ill. #n here.])}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<eceu-fig>]);if main{block([Original illustration supplied separately.])}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<eceu-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context{if not query(<eceu-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let captured(legends:false)=context{
    for (i,x) in query(<eceu-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[#[Figure] #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none or x.title!=none{block([#if x.n!=none{[#[Figure] #x.n. ]}#if x.title!=none{x.title}])}
        if x.note!=none{block(x.note)}
      }
    }
  }
  let body()={abstract();s("body");s("tables");s("figures");appendix()}
  let statements()={
    if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions")}
    for (k,l) in (("conflicts","Competing interests"),("ethics","Ethics"),("data-availability","Data availability"),("ai-use","AI disclosure")){section(l,if named{k}else{k+"-blind"})}
    if present("notes"){block([Additional note#footnote(s("notes"))])}
  }
  if mode=="artwork"{art-source(body());captured();return}
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");s("supplementary");return}
  title();identity()
  if mode=="complete"{body()}else{art-source(body(),main:true)}
  statements()
  section("Abbreviations","abbreviations")
  refs()
  section("Table notes","table-legends")
  if mode=="complete"{section("Supplementary material","supplement");s("supplementary")}
  else if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])}
  if named{section("Permissions","permissions")}
  if mode!="complete"{context if query(<eceu-fig>).len()>0{heading(numbering:none)[Figure captions];captured(legends:true)}}
  section("Additional figure captions","figure-legends")
}
