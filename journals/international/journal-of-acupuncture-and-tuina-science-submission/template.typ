#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","funding","author-contributions") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    let c=a.filter(x=>x.at("corresponding",default:false))
    if c.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x in c{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.enumerate().map(((i,x))=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:12pt,sticky:true)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption.where(position:top): set block(sticky:true)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:6pt)
  set table(inset:(x:4pt,y:4pt))
  show: oni-figures
  let source-art(content, main:false)=content
  let render-appendix() = if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
            set figure(numbering:n=>letter+"."+str(n))
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
  }

  let part=g("document_part",d:"main")
  let article=g("article_type",d:"original")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,strong(meta.title))}
  let title-front()={
    author-front()
    if not meta.is_blind{sec("author-biography",[Author information]);sec("grant-details",[Grant support])}
    sec("funding",[Funding])
  }
  let conflict-page()={pagebreak(weak:true);heading(numbering:none,[Conflict-of-interest notification]);s("competing-interests")}
  let abstract()={
    let keys=((("abstract-objective","abstract-background"),[Objective]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusion]))
    if has(s("abstract")) or keys.any(x=>x.first().any(k=>has(s(k)))){
      heading(numbering:none,[Abstract]);s("abstract")
      for (group,l) in keys{if group.any(k=>has(s(k))){block([*#l:* #group.map(s).join([ ])])}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let manuscript-body()=s("body")
  let declarations()={
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    if ("ethics-statement","consent-participate","consent-publication","animal-studies").any(k=>has(s(k))) or has(s("body")){
      heading(numbering:none,[Compliance with Ethical Standards])
      for (k,l) in (("ethics-statement",[Ethical approval]),("consent-participate",[Consent to participate]),("consent-publication",[Consent to publish]),("animal-studies",[Animal ethics])){sec(k,l)}
    }
    sec("author-contributions",[Author contributions])
    sec("data-availability",[Data availability])
  }
  if part=="title-page"{title-front();return}
  if part=="disclosure"{title-line();sec("competing-interests",[Conflict-of-interest notification]);return}
  if part=="cover-letter"{title-line();if not meta.is_blind{contact();sec("cover-letter",[Cover letter]);sec("competing-interests",[Conflicts of interest])};return}
  if part=="supplement"{title-line();sec("supplementary",[Supplementary material]);sec("supplementary-caption",[Supplementary legends]);bib([References],12pt,15.6pt);return}
  if not meta.is_blind or part=="preview"{title-front();if has(s("body")) or has(s("competing-interests")){conflict-page()};if has(s("body")) or has(s("abstract")){pagebreak(weak:true);title-line()}}
  else{title-line();sec("competing-interests",[Conflicts of interest]);sec("funding",[Funding])}
  abstract()
  manuscript-body()
  s("tables")
  s("figures")
  render-appendix()
  declarations()
  bib([References],12pt,15.6pt)
  if part=="preview"{sec("supplementary",[Supplementary material]);sec("supplementary-caption",[Supplementary legends]);if not meta.is_blind{sec("cover-letter",[Cover letter])}}
  else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplementary material is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
