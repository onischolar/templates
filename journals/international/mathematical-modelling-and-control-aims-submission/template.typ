#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let marks(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
  let correspond=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:.75in,y:1in),columns:if mode in ("main","complete"){2}else{1},numbering:"1",number-align:bottom+center)
  set columns(gutter:10pt)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.4pt,spacing:3pt,justify:true,first-line-indent:(amount:10pt,all:false))
  set heading(numbering:(..n)=>if n.pos().len()<=4{numbering("1.1.",..n)}else{none})
  show heading:set text(size:10pt,weight:"regular")
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(sticky:true,above:12pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first()),n))
  show heading.where(level:1):it=>{counter(math.equation).update(0);it}
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10pt)
  set table(inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show footnote.entry:set text(size:8pt)
  show regex("[!-~]{60,}"):r=>r.text.clusters().chunks(10).map(t=>t.join("")).join(sym.zws)
  let statement(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2.4pt,entry-spacing:3pt)}else{s("bib_manual")}
  }
  let front()={
    if has(g("article_type")){text(size:10pt,style:"italic",g("article_type"));parbreak()}
    block(below:12pt,sticky:true,{set par(first-line-indent:0pt,justify:false,leading:5pt);text(size:15pt,weight:"bold",meta.title)})
    if authors.len()>0{
      block(below:8pt,text(weight:"bold",authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", ")))
      for (i,u) in units.enumerate(){block(above:3pt,[#super(str(i+1))#h(4pt)#u])}
      for a in authors{
        let address=a.at("address",default:"")
        let email=a.at("email",default:"")
        let current=a.at("present_address",default:"")
        let note=a.at("note",default:"")
        let orcid=a.at("orcid",default:"")
        if (address,email,current,note,orcid).any(has) and not a.at("corresponding",default:false){
          block(above:2pt,[#a.name#if has(address){[; #address]}#if has(email){[; #link("mailto:"+email,email)]}#if has(current){[; Present address: #current]}#if has(note){[; #note]}#if has(orcid){[; ORCID: #orcid]}])
        }
      }
      if correspond.len()>0{
        block(above:7pt,below:4pt,{
          set par(first-line-indent:0pt,justify:false)
          for a in correspond{[\*#strong[Correspondence:] #a.name#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("email",default:"")){[; Email: #link("mailto:"+a.email,a.email)]}#if has(a.at("present_address",default:"")){[; Present address: #a.present_address]}#if has(a.at("note",default:"")){[; #a.note]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}];parbreak()}
          if has(g("contact_details")){g("contact_details")}
        })
      }else if has(g("contact_details")){block([#strong[Correspondence:] #g("contact_details")])}
      for k in ("author-note","author-notes","author-contact","present-address"){if has(s(k)){s(k);parbreak()}}
      if has(s("title-note")){s("title-note");parbreak()}
    }
    if has(s("abstract")){
      block(above:10pt,below:8pt,{
        set par(first-line-indent:0pt)
        let omitted(kind)=emph[ (#kind not permitted in the submission abstract; retained in the complete manuscript.)]
        show footnote:f=>if mode=="complete"{[ (Note: #f.body)]}else{omitted("Footnote")}
        if mode=="complete"{text(size:9pt)[#strong[Abstract:] #s("abstract")]}
        else{
          show math.equation:_=>omitted("Equation")
          show figure.where(kind:image):_=>omitted("Figure")
          show figure.where(kind:table):_=>omitted("Table")
          show table:_=>omitted("Table")
          show link:it=>if repr(it.dest).starts-with("<oni-ref-"){omitted("Citation")}else{it}
          text(size:9pt)[#strong[Abstract:] #s("abstract")]
        }
      })
    }
    if meta.keywords_list.len()>0{block(below:7pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("msc")){block(below:6pt,[#strong[Mathematics Subject Classification:] #g("msc")])}
  }
  let cover()={
    heading(numbering:none)[Cover letter]
    block(below:12pt,strong(meta.title))
    if named and authors.len()>0{block(below:10pt,authors.map(a=>a.name).join(", "))}
    if named and has(s("cover-letter")){s("cover-letter")}
    if named and has(s("reviewer-suggestions")){statement("reviewer-suggestions",[Suggested reviewers and editors])}
    if named and has(g("author_homepage")){block([#strong[Author homepage:] #g("author_homepage")])}
  }
  let supplements= (s("supplementary"),s("supplement")).filter(has).join([#parbreak()])
  let supplement(with-refs:false)={
    heading(numbering:none)[Supplementary material]
    block(below:10pt,strong(meta.title))
    if has(supplements){supplements}
    if with-refs{refs()}
  }
  if mode=="cover-letter"{cover()}
  else if mode=="supplement"{supplement(with-refs:true)}
  else{
    set par.line(numbering:if g("line_numbers",d:false){n=>text(size:8pt,str(n))}else{none},numbering-scope:"page")
    show figure:set par.line(numbering:none)
    show table:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    place(top,scope:"parent",float:true,clearance:10pt,block(width:100%,front()))
    statement("abbreviations",[Abbreviations])
    s("body")
    if has(s("figures")){statement("figures",[Figures])}
    if has(s("tables")){statement("tables",[Tables])}
    if named{statement("ethics",[Ethics approval and consent])}else{statement("ethics-blind",[Ethics approval and consent])}
    statement("ai-declaration",[Use of Generative-AI tools declaration])
    if named{
      statement("author-contributions",[Author contributions])
      if has(s("acknowledgements")) or has(s("funding")){
        heading(numbering:none)[Acknowledgments]
        (s("acknowledgements"),s("funding")).filter(has).join([#parbreak()])
      }
    }
    if named{statement("competing-interests",[Conflict of interest])}else{statement("competing-interests-blind",[Conflict of interest])}
    if named{statement("data-availability",[Data availability])}else{statement("data-availability-blind",[Data availability])}
    refs()
    if has(s("appendix")){
      counter(heading).update(0)
      counter(math.equation).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location()).first()
        block(above:12pt,below:6pt,sticky:true,[Appendix #numbering("A",n). #h.body])
      }
      set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first()),n))
      let nodes=s("appendix").at("children",default:(s("appendix"),))
      if not nodes.any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
      for e in nodes{if e.func()==heading and e.depth==1{counter(math.equation).update(0)};e}
    }
    if has(supplements) and mode!="complete"{block(above:10pt,emph[Supplementary material is supplied separately.])}
    if has(supplements){
      if mode=="complete"{set page(columns:1);supplement()}
    }
    if mode=="complete" and named and (has(s("cover-letter")) or has(s("reviewer-suggestions")) or has(g("author_homepage"))){set page(columns:1);pagebreak(weak:true);cover()}
  }
}
