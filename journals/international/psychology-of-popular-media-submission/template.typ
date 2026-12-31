#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"main")
  let named=not meta.is_blind and mode in ("title","complete","cover","main")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=g("short_title")
    let source=if has(rt){str(rt)}else{str(meta.title)}
    let short=""
    for w in source.split(" "){
      let candidate=if short==""{w}else{short+" "+w}
      if candidate.len()>50{break}
      short=candidate
    }
    rt=short
    grid(columns:(1fr,auto),column-gutter:12pt,if has(rt){upper(rt)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let sect(t,k)=if available(k){head(t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",size:10pt,t))
  let titlepage()={
    if has(meta.title) or authors.len()>0{v(3*27.6pt)}
    title()
    if named{
      let aff(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let units=authors.map(aff).flatten().dedup()
      if authors.len()>0{
        block(width:100%,align(center,authors.map(x=>[
          #x.name#if units.len()>1{super(aff(x).map(u=>numbering("1",units.position(y=>y==u)+1)).join(","))}
        ]).join([, ])))
      }
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(numbering("1",i+1))} #u]))}
      let labels=(("Prior dissemination","prior-dissemination"),("Funding","funding"),("Conflicts of interest","conflicts"),("Data availability","data-availability"),("Author contributions","author-contributions"),("Acknowledgments","acknowledgements"))
      let private-extra=if mode in ("title","cover"){(("Ethics statement","ethics"),("Informed consent","consent-participate"),("AI disclosure","ai-declaration"))}else{()}
      let fields=labels+private-extra
      let contact(x)=(("Postal address",x.at("address",default:"")),("Email",x.at("email",default:"")),("Phone",x.at("phone",default:"")),("ORCID",x.at("orcid",default:""))).filter(z=>has(z.last()))
      if available("author-note") or fields.any(z=>available(z.last())) or has(g("fax")) or authors.any(x=>contact(x).len()>0 or x.at("corresponding",default:false) or has(x.at("present_address",default:""))){
        v(12pt)
        head([Author Note])
        s("author-note")
        for x in authors{
          let details=contact(x)
          if x.at("corresponding",default:false) or details.len()>0{
            block([#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}#if details.len()>0{[: #details.map(z=>[#z.first(): #z.last()]).join([; ])]}])
          }
          if has(x.at("present_address",default:"")){block([Current affiliation of #x.name: #x.present_address])}
        }
        if has(g("fax")){block([Fax: #g("fax")])}
        for (label,k) in fields{if available(k){block([#strong(label): #s(k)])}}
      }
    }
  }
  let abs()={
    if available("abstract") or available("body"){head([Abstract]);{set par(first-line-indent:0pt);s("abstract")}}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if available("public-significance") or available("body"){head([Public Policy Relevance Statement]);s("public-significance")}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true);head([References])
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bodyflow(x)=if has(x){
    let p=if x.has("children"){x.children}else{(x,)}
    let first=p.position(y=>y.func()==heading)
    let txt(y)=if y.func()==text{y.text}else if y.has("children"){y.children.map(txt).join("")}else if y.has("body"){txt(y.body)}else{""}
    let p=if first!=none and p.at(first).at("label",default:none)==none and lower(txt(p.at(first).body))=="introduction"{p.slice(0,first)+p.slice(first+1)}else{p}
    oni-run-in-headings(p.join(),levels:(4,5))
  }
  let appendix()=if available("appendix"){
    let material=s("appendix")
    let pieces=if material.func()==[].func(){material.children}else{(material,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let n=calc.max(1,starts.len())
    let prefix=if starts.len()>0{pieces.slice(0,starts.first())}else{()}
    for i in range(n){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let payload=if starts.len()>0{pieces.slice(starts.at(i)+1,starts.at(i+1,default:pieces.len()))}else{pieces}
      if i==0{prefix.join()}
      if starts.len()>0{
        let old=pieces.at(starts.at(i))
        let label=old.at("label",default:none)
        let h=heading(level:1,numbering:_=>[Appendix#if n>1{[ #letter]}#linebreak()],supplement:[Appendix],old.body)
        if label==none{h}else{[#h#label]}
      }else{heading[Appendix]}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:k=>[#letter#k])
        set math.equation(numbering:k=>[(#letter#k)])
        oni-run-in-headings(payload.join())
      }
    }
  }
  let codeblock()=if available("code"){set text(font:("Courier New",)+mono-stack,size:8pt);show raw:set text(font:("Courier New",)+mono-stack,size:8pt);s("code")}
  if mode=="title"{titlepage();return}
  if mode=="cover"{
    if named{
      titlepage()
      block([Article type: #if g("article_type",d:"full")=="brief"{[Brief Report]}else{[Full-length article]}])
      sect("Cover letter","cover-letter")
      sect("Open science badge eligibility","badge-eligibility")
    }
    return
  }
  if mode=="code"{codeblock();return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");if not meta.is_blind{sect("Badge disclosure","badge-disclosure")};return}
  titlepage()
  if available("abstract") or meta.keywords_list.len()>0 or available("public-significance") or available("body"){pagebreak(weak:true);abs()}
  if available("body"){
    pagebreak(weak:true);title()
    bodyflow(s("body"))
  }
  s("tables");s("figures")
  sect("Ethics statement","ethics");sect("Informed consent","consent-participate")
  if not named{sect("Data availability","data-availability")};sect("AI disclosure","ai-declaration")
  refs();appendix()
  if mode=="complete"{
    sect("Supplementary material","supplement");if available("code"){pagebreak(weak:true);codeblock()}
    if named{sect("Cover letter","cover-letter");sect("Badge disclosure","badge-disclosure");sect("Open science badge eligibility","badge-eligibility")}
  }else{
    if available("supplement"){notice([Supplementary material is supplied separately.])}
    if available("code"){notice([Source code is supplied separately.])}
    if named and available("cover-letter"){notice([Cover letter is supplied separately.])}
  }
}
