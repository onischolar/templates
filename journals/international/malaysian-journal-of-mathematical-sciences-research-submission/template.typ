#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let mode=g("export_mode",d:"full")
  let contact=if authors.len()>0{authors.first()}else{none}
  let fin(k)=if named{s(k)}else{s(k+"-blind")}
  let section(t,c)=if has(c){parbreak();strong(t);h(6pt);c;parbreak()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set text(font:("TeX Gyre Pagella",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:15pt,all:true),leading:2pt,spacing:14pt)
  set page(width:7in,height:10in,margin:(top:54pt,bottom:36pt,left:42.5pt,right:36.5pt),numbering:"1",number-align:bottom+left,
    header:context align(right,text(size:7pt,style:"italic")[Malaysian J. Math. Sci.]))
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:28pt,below:19pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set block(above:17pt,below:12pt)
  show heading.where(level:3):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,style:"italic")
  show heading:set align(left)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:12pt,below:12pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.6pt,spacing:1.6pt)
  set figure(numbering:"1",gap:8pt)
  set table(align:center,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.6pt,spacing:1.6pt,justify:true)
  show figure.caption:set block(width:100%,sticky:true,below:6pt)
  show figure.caption:it=>context{
    let content0=[#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}: #it.body]
    block(width:100%,sticky:true,align(if measure(content0).width < 420pt {center}else{left},content0))
  }
  let title-page()={
    align(center,{
      set par(first-line-indent:0pt,leading:2pt,spacing:5pt,justify:false)
      block(width:100%,below:12pt,align(center,text(size:8pt,weight:"bold")[Malaysian Journal of Mathematical Sciences]))
      v(27pt)
      text(size:12pt,weight:"bold",meta.title)
      if named{
        if authors.len()>0{
          v(20pt)
          authors.map(a=>[#a.name#if a==contact{super[\*]}#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}#if has(a.at("orcid",default:"")){h(3pt);text(size:7pt,link(if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid},[ORCID]))}]).join([, ],last:[ and ])
          for (i,u) in units.enumerate(){parbreak();emph[#super(str(i+1)) #u]}
          if contact!=none{
            if has(contact.at("email",default:"")){v(8pt);emph[E-mail: #link("mailto:"+contact.email,contact.email)]}
            parbreak()
            emph[\* Corresponding author: #contact.name]
          }
        }
        if has(s("correspondence")){parbreak();s("correspondence")}
        if has(s("author-note")){parbreak();s("author-note")}
      }
    })
    if has(s("abstract")){
      v(22pt)
      block(width:100%,sticky:true,align(center,text(size:12pt,weight:"bold")[Abstract]))
      block(width:100%,inset:(left:19pt,right:19pt),above:17pt,{
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{
      block(width:100%,inset:(left:19pt,right:19pt),text(size:9pt,[#strong[Keywords:] #meta.keywords_list.sorted().join("; ").]))
    }
  }
  title-page()
  if mode!="title-page" and ("body","bibliography","bib_manual","appendix","acknowledgements","funding","author-contributions","data-availability","data-availability-blind","ethics-statement","ethics-statement-blind","consent","consent-blind","competing-interests","competing-interests-blind","ai-disclosure","ai-disclosure-blind").any(k=>has(s(k))){
    pagebreak(weak:true)
    s("body")
    if named{
      section([Acknowledgement],s("acknowledgements"))
      section([Funding],s("funding"))
      section([Author Contributions],s("author-contributions"))
    }
    section([Data Availability],fin("data-availability"))
    section([Ethics Approval],fin("ethics-statement"))
    section([Informed Consent],fin("consent"))
    let coi=fin("competing-interests")
    if has(coi){section([Conflicts of Interest],coi)}
    else if g("conflict_status")=="none"{section([Conflicts of Interest],[The authors declare no conflict of interest.])}
    else{section([Conflicts of Interest],[Not declared.])}
    section([Declaration of AI Assistance],fin("ai-disclosure"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:10pt)}else{s("bib_manual")}
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
      show heading.where(level:1):h=>{
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        block(width:100%,sticky:true,above:24pt,below:12pt,context strong([Appendix #counter(heading).display("A") #h.body]))
      }
      s("appendix")
    }
  }
}
