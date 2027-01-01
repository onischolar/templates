#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("materials-availability","consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","code-availability","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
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
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    for x in author-notes{if has(x.at("note",default:"")){block([#x.name: #x.note])};if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}}
    contact()
  }
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right,header:if has(g("short_title")){context [#upper(g("short_title"))#h(1fr)#counter(page).display("1")]}else{auto})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"GB")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:15.6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:table).or(figure.where(kind:image)): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, eaddenda:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,align(left,[#f.supplement #if n!=none{n} appears after the references.]))}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table appears after the references.])}])
    if main{content}else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{if p.number!=none and p.title!=none{block(width:100%,align(left,[#strong(p.number)#linebreak()#emph(p.title)]))}else{p.captions};v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{
      p.words
      if p.number!=none and p.title!=none{block(width:100%,align(left,[#strong(p.number)#linebreak()#emph(p.title)]))}else{p.captions}
      p.body
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  })
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n])#linebreak()#if x.title!=none{emph(x.title)}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          pagebreak(weak:true)
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
            set figure(numbering:n=>letter+str(n))
            set math.equation(numbering:n=>[(#letter#n)])
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:15.6pt,sticky:true,align(center,strong([Appendix #letter#if h.body!=[Appendix]{linebreak();h.body}])))
            if starts.len()==0{heading(level:1,[Appendix])}
            oni-run-in-headings(pieces.slice(start,stop).join(),levels:(4,5))
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:15.6pt,align(center,strong(meta.title)))}
  let title-page()={
    v(2em)
    title-line()
    if not meta.is_blind{
      set par(first-line-indent:0pt)
      if a.len()>0{align(center,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}]).join(", "))}
      for (i,u) in orgs.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u.name]))}
      if a.len()>0 or has(s("author-note")) or has(s("acknowledgements")){
        heading(numbering:none,[Author Note])
        if has(s("author-note")){s("author-note")}
        for x in author-notes{
          if has(x.at("note",default:"")){block([#x.name: #x.note])}
          if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}
        }
        if has(s("acknowledgements")){block([*Acknowledgments:* #s("acknowledgements")])}
        contact()
      }
    }
    if has(s("body")) or ("funding","ethics-statement","consent-participate","competing-interests","data-availability","author-contributions").any(k=>has(s(k))){
      pagebreak(weak:true)
      heading(numbering:none,[Compliance with Ethical Standards])
      let na=if meta.is_blind{[Withheld for anonymous review.]}else{[Not Applicable]}
      for (k,label) in (("funding",[Funding]),("ethics-statement",[Ethics Approval]),("consent-participate",[Consent to Participate]),("competing-interests",[Conflicts of Interest/Competing Interests]),("trial",[Clinical Trial Registration]),("data-availability",[Data, Material, or Code Availability]),("author-contributions",[Author Contributions])){
        heading(numbering:none,level:2,label)
        if k=="trial"{if has(g("trial_registration")){g("trial_registration")}else{na}}
        else if k=="data-availability"{
          if has(s(k)) or has(s("materials-availability")) or has(s("code-availability")){s(k);s("materials-availability");s("code-availability")}else{na}
        }else if has(s(k)){s(k)}else if k=="funding" and not meta.is_blind and g("no_funding",d:false){[No funding was received.]}else if k=="competing-interests" and not meta.is_blind and g("conflict_status")=="none"{[The authors declare no competing interests.]}else{na}
      }
      if has(s("consent-publication")){heading(numbering:none,level:2,[Consent for publication]);s("consent-publication")}
    }
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let done=false
    let processed={for e in nodes{e;if not done and e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Methodology]){if has(s("ai-declaration")){heading(numbering:none,level:2,[AI disclosure]);s("ai-declaration")};done=true}}
    if not done{if has(s("ai-declaration")){heading(numbering:none,level:2,[AI disclosure]);s("ai-declaration")}}}
    oni-run-in-headings(processed,levels:(4,5))
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter])};return}
  if part in ("figures","tables","supplement"){
    set footnote.entry(separator:none)
    source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())
    if part=="supplement"{block(width:100%,text(weight:"bold",[Electronic Supplementary Material]));if meta.is_blind{title-line()}else{author-front()};block([Prevention Science]);sec("supplementary",[Supplementary material]);sec("reporting-checklist",[Reporting checklist]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image})}
    return
  }
  title-page()
  if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  let abs-parts=("abstract-background","abstract-methods","abstract-results","abstract-conclusions")
  if has(s("abstract")) or abs-parts.any(k=>has(s(k))){
    heading(numbering:none,[Abstract])
    block(width:100%,{
      set par(first-line-indent:0pt)
      s("abstract")
      for k in abs-parts{if has(s(k)){[ ];s(k)}}
    })
  }
  if meta.keywords_list.len()>0{block([#h(.5in)#emph[Keywords:] #meta.keywords_list.join(", ")])}
  if has(s("body")) or has(s("tables")) or has(s("figures")){pagebreak(weak:true);title-line()}
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  if has(s("appendix")){block([See the appendix following the references and figures.])}
  bib([References],12pt,15.6pt)
  separate-art(table,tail:true)
  separate-art(image,tail:true)
  sec("figure-legends",[Figure legends])
  render-appendix()
  sec("supplementary-caption",[Online Resource captions])
  if part=="preview"{
    sec("supplementary",[Supplementary material])
    sec("reporting-checklist",[Reporting checklist])
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")) or has(s("reporting-checklist")){block([Supplementary material and reporting checklist are supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
