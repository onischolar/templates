#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    let captions={p.words;p.captions}
    if p.above{captions;p.body}else{p.body;captions}
    if p.note!=none{block(above:6pt,align(left,p.note))}
    p.footnotes
  })
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let part=m("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let short=m("short_title")
  if not has(short){
    let acc=""
    for w in str(meta.title).split(" "){
      let candidate=if acc==""{w}else{acc+" "+w}
      if candidate.len()>50{break}
      acc=candidate
    }
    short=acc
  }
  set document(title:meta.title,author:if part in ("manuscript","complete","cover","title"){authors.map(a=>a.name)}else{()})
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),if has(short){upper(short)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw:set text(size:12pt)
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let field(t,k)=if has(s(k)){heading(numbering:none,t);flow(s(k));parbreak()}
  let kv(t,k)=if has(m(k)){block([#t: #m(k)])}
  let note()=if named{
    let keys=("author-note","contact-details","acknowledgements","funding","conflicts","author-contributions","ethics","consent-participate","consent-publication","data-availability","ai-declaration","present-address")
    if keys.any(k=>has(s(k))) or authors.any(a=>("orcid","email","address","phone","present_address").any(k=>has(a.at(k,default:"")))){
      heading(numbering:none)[Author Note]
      flow(s("author-note"))
      for a in authors{
        if has(a.at("orcid",default:"")){block([#a.name: ORCID #a.orcid])}
        if has(a.at("present_address",default:"")){block([#a.name: Present address: #a.present_address])}
        if a.at("corresponding",default:false) or has(a.at("email",default:"")){block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])}
        for k in ("address","phone","note"){if has(a.at(k,default:"")){block(a.at(k))}}
      }
      flow(s("contact-details"))
      for (label,k) in (("Present address details","present-address"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Conflicts of interest","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("AI use disclosure","ai-declaration")){
        if has(s(k)){block([#strong[#label:] #s(k)])}
      }
    }
  }
  let titlepage()={
    v(48pt)
    title()
    if has(m("submission_date")){block(width:100%,align(center,m("submission_date")))}
    if meta.keywords_list.len()>0{block(width:100%,align(center,[#emph[Keywords:] #meta.keywords_list.join(", ")]))}
    if named and authors.len()>0{
      let aff(a)=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      let all-aff=authors.map(aff).flatten().dedup()
      align(center,authors.map(a=>[#a.name#if all-aff.len()>1 and aff(a).len()>0{super(aff(a).map(u=>str(all-aff.position(v=>v==u)+1)).join(","))}]).join(", ",last:" and "))
      for (i,u) in all-aff.enumerate(){
        block(width:100%,align(center,[#if all-aff.len()>1{super(str(i+1))}#u]))
      }
    }
    note()
  }
  let abstract()={
    if has(s("abstract")){
      heading(numbering:none)[Abstract]
      {set par(first-line-indent:0pt);flow(s("abstract"))}
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{flow(s("bib_manual"))}
  }
  let appendix()=if has(s("appendix")){
    let x=s("appendix")
    let bits=if x.has("children"){x.children}else{(x,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).depth==1)
    let count=calc.max(1,cuts.len())
    for i in range(count){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:15.6pt,sticky:true,align(center,[#strong[Appendix#if count>1{[ #letter]}]#linebreak()#if h.body!=[Appendix]{strong(h.body)}]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        flow(bits.slice(start,stop).join())
      }
    }
  }
  let supplement()={
    title()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    field("Supplementary material","supplement")
    field("Supplementary material","supplementary")
    field("Supplementary captions","supplementary-caption")
  }
  let cover()={
    heading(numbering:none)[Cover letter]
    title()
    if named{
      for a in authors{block([#a.name#if has(a.at("email",default:"")){[: #a.email]}])}
      kv([Manuscript type],"article_type")
      field("Cover letter","cover-letter")
      field("Disclosure of prior data uses","prior-data-use")
      field("Suggested reviewers","suggested-reviewers")
      field("Professional focus","professional-focus")
      field("AI use disclosure","ai-declaration")
    }
  }
  if part=="title"{titlepage()}
  else if part=="abstract"{title();abstract()}
  else if part=="cover"{cover()}
  else if part=="supplement"{supplement();refs()}
  else{
    titlepage()
    let abs=has(s("abstract")) or meta.keywords_list.len()>0
    if abs{pagebreak(weak:true);abstract()}
    if has(s("body")){pagebreak(weak:true);title()}
    let body=s("body")
    let bits=if not has(body){()}else if body.has("children"){body.children}else{(body,)}
    let buckets=(("Introduction","introduction"),("Methods","methods"),("Results","results"),("Discussion","discussion"),("Conclusion","conclusion"))
    let merged=()
    let shown=()
    let methods-pos=bits.position(n=>n.func()==heading and n.depth==1 and n.body.func()==text and lower(n.body.text) in ("method","methods","materials and methods"))
    let method-end=if methods-pos!=none{range(methods-pos+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).depth==1)}else{none}
    let explicit=bits.position(n=>n.func()==heading and n.body.func()==text and lower(n.body.text)=="transparency and openness")
    let trans()=if explicit==none and has(s("transparency-and-openness")){heading(level:2,numbering:none)[Transparency and Openness];flow(s("transparency-and-openness"));parbreak()}
    for (i,n) in bits.enumerate(){
      if method-end==i{merged.push(trans())}
      if explicit==i{merged.push(n);merged.push(parbreak());merged.push(s("transparency-and-openness"));merged.push(parbreak());continue}
      if n.func()==heading and n.depth==1 and n.body.func()==text{
        let words=lower(n.body.text)
        let is-intro=words=="introduction"
        if not is-intro{merged.push(n)}
        for (label,k) in buckets{
          if (lower(label)==words or (k=="methods" and words in ("method","materials and methods"))) and has(s(k)) and k not in shown{
            merged.push(parbreak());merged.push(s(k));merged.push(parbreak());shown.push(k)
          }
        }
      }else{merged.push(n)}
    }
    if methods-pos!=none and method-end==none{merged.push(trans())}
    if "introduction" not in shown{flow(s("introduction"))}
    flow(merged.join())
    for (label,k) in buckets.slice(1){
      if k not in shown{field(label,k)}
      if k=="methods" and methods-pos==none{trans()}
    }
    field("Ethics approval","ethics-blind")
    field("Informed consent","consent-blind")
    field("Data availability","data-availability-blind")
    field("AI use disclosure","ai-declaration-blind")
    refs()
    if has(s("tables")){pagebreak(weak:true);flow(s("tables"))}
    if has(s("figures")){pagebreak(weak:true);flow(s("figures"))}
    appendix()
    if part=="complete"{
      if has(s("supplement")) or has(s("supplementary")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
      if named and ("cover-letter","prior-data-use","suggested-reviewers","professional-focus").any(k=>has(s(k))){pagebreak(weak:true);cover()}
    }else{
      if has(s("supplement")) or has(s("supplementary")) or has(s("supplementary-caption")){block([Supplementary material is supplied separately.])}
      if named and ("cover-letter","prior-data-use","suggested-reviewers","professional-focus").any(k=>has(s(k))){block([The cover letter and editorial information are supplied separately.])}
    }
  }
}
