#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let private-declarations=("funding","conflicts","ethics","consent","consent-publication","data-availability","materials-availability","code-availability","author-contributions","ai-declaration")
  let s(k)=slots.at(if meta.is_blind and k in private-declarations{k+"-blind"}else{k},default:[])
  let part=g("document_part",d:"main")
  let a=if meta.is_blind{()}else{meta.authors}
  let author-name(x)=if has(x.at("name_en",default:"")){x.name_en}else{x.name}
  let unit-name(x)=if has(x.at("name_en",default:"")){x.name_en}else{x.name}
  let units(x)=x.at("affiliation_list",default:()).filter(v=>has(unit-name(v)))
  let orgs=a.map(units).flatten().dedup(key:v=>unit-name(v))
  let marks(x)=units(x).map(v=>str(orgs.position(o=>unit-name(o)==unit-name(v))+1)).join(",")
  set document(title:meta.title,author:a.map(author-name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=if g("double_spacing",d:false){15.6pt}else{8.7pt}
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:6pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:3pt))
  show footnote.entry:set text(size:9pt)
  let title()=block(width:100%,sticky:true,below:10pt,text(size:16pt,weight:"bold",meta.title))
  let sec(k,t)=if has(s(k)){heading(level:1,numbering:none,outlined:false,t);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:5pt,entry-spacing:5pt,hanging-indent:12pt)}else{s("bib_manual")}
  }
  let front()={
    title()
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#author-name(x)#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("note",default:"")) or has(x.at("present_address",default:"")){footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #unit-name(u)])}
      for x in a{
        let address=x.at("address",default:"")
        if has(address) and not units(x).any(v=>address in (v.name,v.at("name_en",default:""))){block(width:100%,[#author-name(x): #address])}
        if has(x.at("email",default:"")) or x.at("corresponding",default:false){block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#author-name(x)#if has(x.at("email",default:"")){[, #x.email]}])}
      }
    }
  }
  let cover()={
    if not meta.is_blind{
      title()
      let responsible=a.filter(x=>x.at("corresponding",default:false))
      if responsible.len()==0 and a.len()>0{responsible=(a.first(),)}
      for x in responsible{
        block(width:100%,[#strong[Corresponding author:] #author-name(x)])
        for v in units(x){block(width:100%,unit-name(v))}
        if has(x.at("address",default:"")){block(width:100%,x.address)}
        if has(x.at("email",default:"")){block(width:100%,x.email)}
        let phone=x.at("phone",default:x.at("telephone",default:""))
        if has(phone){block(width:100%,[#strong[Telephone:] #phone])}
      }
      if has(g("cover_address")){block(width:100%,[#strong[Correspondence address:] #g("cover_address")])}
      if has(g("cover_phone")){block(width:100%,[#strong[Telephone:] #g("cover_phone")])}
      sec("contact-details",[Correspondence])
      sec("cover-letter",[Cover letter])
      sec("reviewer-suggestions",[Suggested reviewers])
    }
  }
  let declarations()={
    let ds=(("funding","Funding"),("conflicts","Competing interests"),("ethics","Ethics approval"),("consent","Consent"),("consent-publication","Consent for publication"),("data-availability","Data availability"),("materials-availability","Materials availability"),("code-availability","Code availability"),("author-contributions","Authors’ contributions"),("ai-declaration","Declaration of AI use"))
    if ds.any(v=>has(s(v.first()))){
      heading(level:1,numbering:none,outlined:false)[Declarations]
      for (key,label) in ds{if has(s(key)){heading(level:2,numbering:none,outlined:false,label);s(key)}}
    }
  }
  let cover-image()={
    show figure.where(kind:image):set figure(numbering:none)
    sec("cover-image",[Cover image]);sec("cover-image-description",[Cover image description])
  }
  if part=="cover-letter"{cover();return}
  if part=="cover-image"{cover-image();return}
  if part=="supplement"{title();sec("supplement",[Supplementary information]);if has(s("supplement")){bib()};return}
  if part=="title-page"{front();return}
  if part in ("main","complete"){
    front()
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    s("body");s("figures");s("tables")
    declarations()
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    if has(s("appendix")){heading(level:1,numbering:none)[Appendix];s("appendix")}
    bib()
    if part=="complete"{
      if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary information])}
      if has(s("cover-image")) or has(s("cover-image-description")){pagebreak(weak:true);cover-image()}
      if not meta.is_blind and (has(s("cover-letter")) or has(s("reviewer-suggestions")) or has(g("cover_phone")) or has(g("cover_address")) or has(s("contact-details"))){pagebreak(weak:true);cover()}
    }
  }
}
