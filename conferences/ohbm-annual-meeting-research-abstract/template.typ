#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}

  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:0pt,leading:2.65pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,style:"italic")
  set figure(gap:6pt)
  show:oni-figures
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt)
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  if has(meta.title){block(width:100%,sticky:true,below:12pt,align(center,{set par(justify:false);text(size:17pt,weight:"regular",hyphenate:false,meta.title)}))}
  if named and authors.len()>0{
    let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
    let units=authors.map(unit).flatten().dedup()
    let presenter=calc.max(1,g("presenting_author",d:1))
    block(width:100%,align(center,{set par(justify:false);text(size:12pt,authors.enumerate().map(pair=>{
      let (i,a)=pair
      let nums=unit(a).map(u=>str(units.position(x=>x==u)+1))
      [#a.name#if nums.len()>0{super(nums.join(","))}#if i+1==presenter{super([\*])}]
    }).join(", "))}))
    for (i,u) in units.enumerate(){block(width:100%,align(center,{set par(justify:false);text(size:11pt,[#super(str(i+1)) #u])}))}
    if presenter <= authors.len(){block(width:100%,align(center,text(size:10pt,[\* Presenting author])))}
  }
  notice([Online submission proof — enter the four research sections in the OHBM form (650 words including figure captions; up to two original figures and five references).])
  let sections=(("abstract-background",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
  let structured=sections.any(pair=>has(s(pair.first())))
  if structured{
    for (i,pair) in sections.enumerate(){
      let (k,l)=pair
      heading(l)
      if has(s(k)){s(k)}else if i==0 and has(s("abstract")){s("abstract")}
    }
    if has(s("abstract")) and has(s("abstract-background")){
      heading[Additional summary]; notice([This is not a separate OHBM form field.]);s("abstract")
    }
    if has(s("body")){heading[Additional draft text];notice([Review this text alongside the four required form sections.]);s("body")}
  }else{
    if has(s("abstract")){heading[Introduction];s("abstract")}
    if has(s("body")){s("body")}
    if not has(s("body")){if not has(s("abstract")){heading[Introduction]};heading[Methods];heading[Results];heading[Conclusion]}
  }
  if has(s("figures")){heading[Figures];s("figures")}
  if has(s("tables")){heading[Additional tables];notice([The OHBM form has a separate Figures upload area. These tables are retained in this proof.]);s("tables")}
  heading[References]
  if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2.65pt,entry-spacing:3pt,hanging-indent:0pt)}
  else if has(s("bib_manual")){s("bib_manual")}
  else{[not applicable]}
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading[Acknowledgement]
    s("acknowledgements");s("funding")
  }
  if has(meta.keywords_list) or has(g("primary_category")) or has(g("secondary_category")) or has(g("study_classification")) or has(g("software_demo")) or has(g("reproducibility_challenge")) or has(s("ethics")) or has(s("anonymous-ethics")) or has(s("competing-interests")) or has(s("anonymous-competing-interests")){
    heading[Submission information]
    if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
    let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
    field([Primary category:],g("primary_category"))
    field([Secondary category:],g("secondary_category"))
    field([Study classification:],g("study_classification"))
    field([Ethics approval or exemption:],s(if named{"ethics"}else{"anonymous-ethics"}))
    field([First-author financial disclosure:],s(if named{"competing-interests"}else{"anonymous-competing-interests"}))
    field([Software demo:],g("software_demo"))
    field([Reproducibility challenge:],g("reproducibility_challenge"))
  }
  if has(s("appendix")) or has(s("supplementary")){heading[Additional material];notice([These are not separate fields in the standard OHBM abstract form. The complete material is retained for your review.] )}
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
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([#[Appendix] #letter. #it.body]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        parts.slice(start,end).join()
      }
    }
  }


  sec("supplementary",[Supplementary material])
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
}
