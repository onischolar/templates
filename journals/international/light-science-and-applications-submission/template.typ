#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(if (meta.is_blind) and k in ("competing-interests","data-availability") {k+"-blind"} else {k},default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none, "", [], (), [ ])
  let part=g("document_part",d:"main")
  let authors=if meta.is_blind {()} else {meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:.8em,bottom-edge:0pt)
  set par(leading:14pt,spacing:14pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if part=="main" and g("line_numbers",d:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document",number-clearance:9pt)
  show table:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set block(above:18pt,below:10pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show heading.where(level:5):set text(size:10pt,style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:4pt,y:4pt))
  show table:set text(size:10pt)
  show table.cell:set par(leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let section(k,title)=if has(s(k)){heading(level:1,outlined:false,title);s(k)}
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(level:1,numbering:none,outlined:false)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:14pt,entry-spacing:14pt,hanging-indent:18pt)}
      else{s("bib_manual")}
    }
  }
  let front()={
    if has(meta.title){block(width:100%,above:0pt,below:12pt,sticky:authors.len()>0,text(size:16pt,weight:"bold",meta.title))}
    if authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a in contacts{super("*")}]).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,below:5pt,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")){block(width:100%,below:4pt,[#a.name: #link("mailto:"+a.email,a.email)])}
      }
      if contacts.len()>0{
        block(width:100%,below:4pt,[*Corresponding author(s):* #contacts.map(a=>a.name).join(", ")])
        if has(g("corresponding_phone")){block(width:100%,below:4pt,[Telephone: #g("corresponding_phone")])}
        if has(g("corresponding_address")){block(width:100%,below:4pt,[Address: #g("corresponding_address")])}
      }
    }
  }
  if part=="supplement" {
    heading(level:1)[Supplementary Information]
    front()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    show heading.where(level:1):set heading(numbering:"S1")
    s("supplementary-information")
    refs()
  }else{
    front()
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
    // The official guide prohibits prose footnotes. Render the author's content parenthetically.
    {
      let inline-notes(x)={
        if x.func()==footnote {[ (#x.body)]}
        else if x.has("children"){x.children.map(inline-notes).join()}
        else if x.func() in (emph,strong,underline,strike){x.func()(inline-notes(x.body))}
        else{x}
      }
      inline-notes(s("body"))
      if has(s("methods")){
        heading(level:1)[Materials and methods]
        inline-notes(s("methods"))
      }
      section("code-availability",[Code availability])
      section("data-availability",[Data availability])
      if has(s("appendix")){
        counter(heading).update(0)
        let ap=s("appendix")
        let nodes=if ap.has("children"){ap.children}else{(ap,)}
        let starts=nodes.filter(x=>x.func()==heading and x.at("depth",default:1)==1)
        set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1 {[Appendix #numbering("A",n.first()):]}else{numbering("A.1",..n)}},supplement:[Appendix])
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let number(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
        set figure(numbering:number)
        set math.equation(numbering:n=>[(#number(n))])
        if starts.len()==0{heading(level:1,numbering:none)[Appendix]}
        ap
      }
    }
    if has(s("supplementary-information")){block(width:100%,above:10pt,[Supplementary information accompanies the manuscript on the Light: Science & Applications website (#link("https://www.nature.com/lsa","https://www.nature.com/lsa")).])}
    if part == "main" {
      if slots.at("supplementary-information", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary Information: Not included in this submission — export Document output → Supplementary Information.]))
      }
    }
    refs()
    if not meta.is_blind{
      section("acknowledgements",[Acknowledgements])
      section("funding",[Funding])
      section("author-contributions",[Author Contributions])
    }
    section("competing-interests",[Conflict of Interest])
  }
}
