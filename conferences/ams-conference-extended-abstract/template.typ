#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let corr=authors.at(calc.max(0,g("corresponding_author_number",d:1)-1),default:none)
  let contact=if named and corr!=none{
    [Corresponding author address: #corr.name#if has(g("corresponding_address")){[, #g("corresponding_address")]}else if unit(corr).len()>0{[, #unit(corr).join("; ")]}#if has(corr.at("email",default:"")){[; e-mail: #corr.email]}.]
  }else if named and has(g("corresponding_address")){[Corresponding author address: #g("corresponding_address").]}else{none}
  let has-contact=has(contact) or (named and has(s("author-note")))
  let symbol(_) = "*"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let a4=g("paper_size",d:"us-letter")=="a4"
  set page(paper:if a4{"a4"}else{"us-letter"},margin:(top:1in,bottom:if a4{1.75in}else{1in},left:1in,right:1in),columns:2)
  set columns(gutter:.25in)
  set text(font:("Arial",)+latin-sans,size:9pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:.15in,all:true),leading:1.35pt,spacing:5pt)
  set footnote(numbering:"*")
  set footnote.entry(clearance:7pt,gap:3pt,separator:line(length:80pt,stroke:.4pt))
  show footnote.entry:set text(font:latin-serif,size:9pt,top-edge:.75em,bottom-edge:-.25em)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  set heading(numbering:"1.1")
  show heading:set text(size:9pt,weight:"bold")
  show heading:it=>context{
    block(width:100%,above:10.35pt,below:6pt,sticky:true,{
      set text(size:9pt,weight:"bold")
      set par(justify:false,first-line-indent:0pt)
      let title=if it.level==1{upper(it.body)}else{emph(it.body)}
      if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#if it.level==1{[.]} #title]}else{title}
    })
  }
  set math.equation(numbering:"(1)")
  show:oni-figures
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure(gap:5pt)
  show figure.caption:set text(size:9pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(left)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  let front()=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:1.35pt,spacing:1.35pt)
    grid(columns:(50pt,1fr,50pt),align:(left,center,right),strong(g("paper_number")),text(size:11pt,weight:"bold",upper(meta.title)),[])
    if named and authors.len()>0{
      v(10.35pt)
      for u in authors.map(unit).dedup(){
        let aa=authors.filter(a=>unit(a)==u)
        align(center,aa.map(a=>[#a.name#if has-contact and a==corr{[ ];text("*")}]).join(", "))
        if u.len()>0{align(center,u.join("; "))}
        v(4pt)
      }
    }
  })
  place(top,scope:"parent",float:true,clearance:18pt,front())
  if has-contact{
    show footnote:n=>if n.numbering==symbol{[]}else{n}
    block(height:0pt,above:0pt,below:0pt,footnote(numbering:symbol,[
      #contact#if named and has(s("author-note")){parbreak();s("author-note")}
    ]))
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
  if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:10.35pt,below:6pt,sticky:true,text(size:9pt,weight:"bold",[APPENDIX #letter. #upper(it.body)]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:1.35pt,hanging-indent:.15in)}else{s("bib_manual")}
  }
  sec("supplementary",[Supplementary material])
}
