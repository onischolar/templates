#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_part",d:"main")
  let safe(k)=s(if named{k}else{k+"-blind"})
  let lead=9.92pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:72pt,right:36pt,top:72pt,bottom:54pt),numbering:none,
    header:context if counter(page).get().first()>1 and mode in ("main","complete"){
      set align(center)
      set text(font:latin-sans,size:8pt)
      [== D R A F T ==];linebreak()
      [Journal: NETWORK NEUROSCIENCE / Title: #meta.title]
      if named and authors.len()>0{linebreak();[Authors: #authors.map(a=>a.name).join(", ")]}
    },footer:context if counter(page).get().first()>1{align(center,[–#counter(page).display("1")–])})
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US")
  set par(leading:lead,spacing:lead,first-line-indent:12pt,justify:false)
  set par.line(numbering:if m("line_numbers",d:true) and mode in ("main","complete"){n=>text(size:5.5pt,str(n))}else{none},numbering-scope:"document",number-clearance:8pt)
  set heading(numbering:none)
  show heading:set text(font:latin-sans,size:11pt,weight:"bold")
  show heading:set block(above:22pt,below:12pt,sticky:true)
  show heading.where(level:1):h=>upper(h.body)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:10.5pt,weight:"regular",style:"italic")
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show table.cell:set par(leading:8pt,spacing:2pt,first-line-indent:0pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt)
  set figure.caption(separator:[. ])
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let affs(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=authors.map(affs).flatten().dedup()
  let title-block()={
    set par(first-line-indent:0pt)
    if mode in ("main","complete"){
      block(width:100%,below:32pt,align(center,text(font:latin-sans,size:14pt,[Journal: NETWORK NEUROSCIENCE])))
      block(width:100%,below:25pt,text(font:latin-sans,size:12pt,weight:"bold",[RESEARCH]))
    }
    if has(meta.title){block(width:100%,below:16pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
    if named and authors.len()>0{
      block(width:100%,below:25pt,align(center,authors.map(a=>[
        #a.name#if affs(a).len()>0{super(affs(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
      ]).join([, ],last:[, and ])))
      for (i,u) in orgs.enumerate(){block(width:100%,below:7pt,align(center,text(size:8pt)[#super(str(i+1)) #u]))}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in contacts{
        let em=if has(m("correspondence_email")){m("correspondence_email")}else{a.at("email",default:"")}
        block(width:100%,below:5pt,align(center,text(size:10pt)[Correspondence: #a.name #if has(em){[– #em]}]))
      }
      if has(s("author-note")){s("author-note");parbreak()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let method-extra()={
    if has(safe("ethics")){heading(level:2,numbering:none,[Ethical approval]);safe("ethics");parbreak()}
    if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in research]);safe("ai-disclosure");parbreak()}
  }
  let body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)) in ("methods","materials and methods","methodology","material and methods"))
    if methods!=none{
      let n=nodes.slice(methods+1).position(h=>h.func()==heading and h.depth==1)
      let end=if n==none{nodes.len()}else{methods+n+1}
      nodes.slice(0,end).join();method-extra();nodes.slice(end).join()
    }else{nodes.join();if has(safe("ethics")) or has(safe("ai-disclosure")){heading[Methods];method-extra()}}
    s("tables");s("figures")
  }
  let supporting()={
    heading(numbering:none,[Supporting Information])
    title-block()
    set par(first-line-indent:0pt)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    s("supplementary")
    if has(s("appendix")){heading(numbering:none,[Appendix material]);set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0);s("appendix")}
  }
  let cover()=if named{
    heading(numbering:none,[Cover letter])
    title-block();s("cover-letter")
  }
  if mode=="supporting"{supporting();refs()}
  else if mode=="cover-letter"{cover()}
  else{
    title-block()
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
    part("abstract",[Abstract])
    part("author-summary",[Author Summary])
    body()
    if named or has(safe("ai-writing")){
      if has(s("acknowledgements")) or has(s("funding")) or has(safe("ai-writing")){
        heading(numbering:none,[Acknowledgments])
        if named{s("acknowledgements");parbreak();if has(s("funding")){field([Funding information:],s("funding"))}}
        safe("ai-writing")
      }
    }
    if named{part("author-contributions",[Author Contributions])}
    if has(safe("data-availability")){heading(numbering:none,[Data Availability]);safe("data-availability")}
    part("supporting-description",[Supporting Information])
    if has(s("supplementary")) or has(s("appendix")){block([Supporting information, including material written as appendices, is supplied separately.])}
    if has(safe("competing-interests")){heading(numbering:none,[Competing Interests]);safe("competing-interests")}
    refs()
    part("technical-terms",[Technical Terms])
    if mode=="complete"{
      if has(s("supplementary")) or has(s("appendix")){pagebreak(weak:true);supporting()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }else if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
}
