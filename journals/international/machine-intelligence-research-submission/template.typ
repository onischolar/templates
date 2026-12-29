#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let named=not meta.is_blind
  let slots=if named{slots}else{
    let out=slots
    for k in ("ai-declaration","competing-interests","data-availability","ethics-approval","consent-publication"){
      if k in out{let _=out.remove(k)}
      if k+"-blind" in out{out.insert(k,out.at(k+"-blind"))}
    }
    out
  }
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let word=g("layout",d:"word")=="word"
  let mode=g("document_part",d:"main")
  let size=if word{9pt}else{10pt}
  let font=if word{latin-serif}else{("Latin Modern Roman",)+latin-serif}
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-affs=authors.map(units).flatten().dedup()
  let section(k,t,always:false)={
    if always or has(s(k)){heading(numbering:none,t);if has(s(k)){s(k)}}
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      render-bib(s("bibliography"),size:if word{7.5pt}else{9pt},leading:2.5pt,entry-spacing:0pt)
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:if word{210mm}else{155mm},height:if word{297mm}else{235mm},
    margin:if word{(x:70.9pt,y:72pt)}else{(x:51pt,top:53pt,bottom:59pt)},
    columns:1,
    header:if word{align(center,text(size:10.5pt,weight:"bold")[Machine Intelligence Research])}else{none},
    numbering:if word{none}else{"1"},number-align:bottom+center)
  set text(font:font,size:size,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:12pt-size,spacing:12pt-size,justify:true,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:"1.1")
  show heading:set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:if word{10.5pt}else{11pt},weight:"bold")
  show heading.where(level:1):set text(size:if word{14pt}else{14.3pt})
  show heading.where(level:2):set text(size:if word{10.5pt}else{12pt})
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
      link(r.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else{r}
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption:set align(center)
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:7.5pt)
  if mode=="supplement"{
    set page(header:none,numbering:"1")
    section("supplementary",[Supplementary Material])
    refs()
    return
  }
  if mode=="cover-letter"{
    set page(paper:"a4",header:none,numbering:none,margin:1in)
    set text(size:11pt)
    if has(meta.title){block(width:100%,below:12pt,text(weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
    return
  }
  {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if has(meta.title){
      block(width:100%,above:if word{4pt}else{58pt},below:if word{30pt}else{17pt},
        align(center,text(size:if word{16pt}else{17.2pt},weight:if word{"bold"}else{"regular"},meta.title)))
    }
    if authors.len()>0{
      align(center,text(size:12pt,authors.map(a=>[
        #a.name#let u=units(a)
        #if u.len()>0{super(u.map(v=>str(all-affs.position(x=>x==v)+1)).join(","))}
        #if a.at("corresponding",default:false){super("*")}
      ]).join(", ")))
      for (i,u) in all-affs.enumerate(){align(center,text(size:if word{8pt}else{10.9pt},[#super(str(i+1)) #u]))}
    }
    if named{
      for a in authors{
        for (k,label) in (("present_address","Present address"),("note","Author note"),("email","E-mail"),("orcid","ORCID")){
          if has(a.at(k,default:"")){align(center,text(size:8pt,[#a.name — #label: #a.at(k)]))}
        }
      }
      for k in ("author-note","contact-details"){if has(s(k)){s(k)}}
    }
  }
  if has(s("abstract")){
    block(width:100%,above:if word{14pt}else{34pt},below:8pt,inset:(x:if word{0pt}else{24pt}),{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
      if not word{align(center,strong[Abstract]);v(5pt)}else{strong[Abstract:];h(.3em)}
      if mode=="main"{
        show link: it=>if repr(it.dest).starts-with("<oni-ref-"){[(Reference not permitted in abstract; retained in complete proof.)]}else{it}
        show regex("\\[\\d+(?:(?:,|–|-)\\s*\\d+)*(?:,\\s*(?:p|pp)\\.\\s*\\d+(?:–\\d+)?)?\\]"): _=>[(Reference not permitted in abstract; retained in complete proof.)]
        s("abstract")
      }else{s("abstract")}
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:if word{12pt}else{28pt},inset:(x:if word{0pt}else{24pt}),
      text(size:if word{9pt}else{8pt},[#strong[Keywords:] #meta.keywords_list.join(", ")]))
  }
  let body={
    slots.at("body",default:[])
    if named{section("acknowledgements",[Acknowledgments]);section("funding",[Funding])}
    section("ai-declaration",[AIGC disclosure statement],always:true)
    section("competing-interests",[Declarations of conflict of interest],always:true)
    section("ethics-approval",[Ethics approval])
    section("consent-publication",[Consent for publication])
    section("data-availability",[Availability of data and materials])
    if named{section("author-contributions",[Authors' contributions])}
    if has(s("appendix")){
      counter(heading).update(0)
      {
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):h=>context block(width:100%,above:10pt,below:6pt,sticky:true,[
          Appendix #numbering("A",counter(heading).at(h.location()).first()) #h.body
        ])
        let a=s("appendix")
        if not (if a.has("children"){a.children}else{(a,)}).any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix]}
        a
      }
    }
    refs()
    if named and (has(s("biography")) or has(s("author-biographies"))){
      heading(numbering:none)[Biographies]
      set text(size:if word{7.5pt}else{10pt})
      show figure.where(kind:image):f=>align(left,f.body)
      show image:set image(width:1in,height:1.25in,fit:"contain")
      s("biography")
      s("author-biographies")
    }
    if mode=="complete"{
      if has(s("supplementary")){section("supplementary",[Supplementary Material])}
      if named{section("cover-letter",[Cover Letter])}
    }else{
      if has(s("supplementary")){[(Supplementary material is supplied separately.)]}
      if named and has(s("cover-letter")){[(Cover letter is a separate submission item.)]}
    }
  }
  if word{columns(2,gutter:21.2pt,body)}else{body}
}
