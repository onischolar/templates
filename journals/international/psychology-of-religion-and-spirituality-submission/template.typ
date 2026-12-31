#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration","transparency"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=g("short_title")
    if not has(rt){
      let short=""
      for w in str(meta.title).split(" "){
        let candidate=if short==""{w}else{short+" "+w}
        if candidate.len()>50{break}
        short=candidate
      }
      rt=short
    }
    grid(columns:(1fr,auto),column-gutter:12pt,if has(rt){upper(rt)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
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
  let wordcounts()={}
  let titlepage()={
    title()
    if named{
      let aff(x)=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let units=authors.map(aff).flatten().dedup()
      block(width:100%,align(center,authors.map(x=>{
        [#x.name#if units.len()>1{super(aff(x).map(u=>numbering("a",units.position(y=>y==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}]
      }).join([, ])))
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(numbering("a",i+1))} #u]))}
      for x in authors{
        let details=(("Postal address",x.at("address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:"")))
        if x.at("corresponding",default:false) or details.any(z=>has(z.last())){
          block([#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}: #details.filter(z=>has(z.last())).map(z=>[#z.first(): #z.last()]).join([; ])])
        }
      }
      wordcounts()
      if ("author-note","prior-dissemination","funding","conflicts","data-availability","author-contributions","acknowledgements").any(available){
        head([Author Note]);s("author-note")
        for (label,k) in (("Prior dissemination","prior-dissemination"),("Funding","funding"),("Conflicts of interest","conflicts"),("Data availability","data-availability"),("Author contributions","author-contributions"),("Acknowledgments","acknowledgements")){if available(k){block([#strong(label): #s(k)])}}
      }
    }
  }
  let ab-parts=(([Objective],"abstract-objective"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions"))
  let has-abstract=available("abstract") or ab-parts.any(p=>available(p.last()))
  let abs()={
    if has-abstract or available("body"){head([Abstract]);{
      set par(first-line-indent:0pt)
      let filled=ab-parts.filter(p=>available(p.last())).map(p=>[#strong[#p.first():] #s(p.last())])
      if filled.len()>0{filled.join([ ]);parbreak()}
      s("abstract")
    }}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true);head([References])
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bodyflow(x)=if has(x){
    let p=if x.has("children"){x.children}else{(x,)}
    let first=p.position(y=>y.func()==heading)
    let txt(y)=if y.func()==text{y.text}else if y.has("children"){y.children.map(txt).join("")}else if y.has("body"){txt(y.body)}else{""}
    let p=if first!=none and lower(txt(p.at(first).body))=="introduction"{p.slice(0,first)+p.slice(first+1)}else{p}
    oni-run-in-headings(p.join(),levels:(4,5))
  }
  let appendix()=if available("appendix"){
    pagebreak(weak:true);head([Appendix])
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)
    set figure(numbering:n=>[A#n]);bodyflow(s("appendix"))
  }
  let codeblock()=if available("code"){set text(font:("Courier New",)+mono-stack,size:8pt);show raw:set text(font:("Courier New",)+mono-stack,size:8pt);s("code")}
  if mode=="title"{titlepage();return}
  if mode=="cover"{if named{titlepage();sect("Cover letter","cover-letter");sect("Prior dissemination","prior-dissemination");sect("Open science badge eligibility","badge-eligibility")};return}
  if mode=="code"{codeblock();return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");if not meta.is_blind{sect("Badge disclosure","badge-disclosure")};return}
  titlepage()
  if has-abstract or meta.keywords_list.len()>0 or available("body"){pagebreak(weak:true);abs()}
  if available("body"){
    pagebreak(weak:true);title()
    let b=s("body");let p=if b.has("children"){b.children}else{(b,)}
    let k=p.position(x=>x.func()==heading and x.body in ([Discussion],[DISCUSSION],[General Discussion]))
    let end=if k==none{p.len()}else{range(k+1,p.len()).find(j=>p.at(j).func()==heading and p.at(j).at("depth",default:1)==1)}
    let stop=if end==none{p.len()}else{end}
    let m=p.position(x=>x.func()==heading and x.body in ([Method],[Methods],[Materials and Methods],[Materials and methods],[METHODS]))
    let m-end=if m==none{p.len()}else{range(m+1,p.len()).find(j=>p.at(j).func()==heading and p.at(j).at("depth",default:1)==1)}
    let mend=if m-end==none{p.len()}else{m-end}
    let method-notes()={
      if available("ethics"){heading(level:2,numbering:none)[Ethics statement];s("ethics")}
      if available("consent-participate"){heading(level:2,numbering:none)[Informed consent];s("consent-participate")}
      if available("ai-declaration"){heading(level:2,numbering:none)[AI use disclosure];s("ai-declaration")}
      if available("transparency") or available("data-availability"){heading(level:2,numbering:none)[Transparency and openness];s("transparency");if available("data-availability"){parbreak();s("data-availability")}}
    }
    let part()={
      if mend<=stop{
        bodyflow(p.slice(0,mend).join());method-notes();bodyflow(p.slice(mend,stop).join())
        
        bodyflow(p.slice(stop).join())
      }else{
        bodyflow(p.slice(0,stop).join())
        
        bodyflow(p.slice(stop,mend).join());method-notes();bodyflow(p.slice(mend).join())
      }
    }
    part();
  }
  s("tables");s("figures");refs();appendix()
  if not available("body"){sect("Transparency and openness","transparency");sect("Ethics statement","ethics");sect("Informed consent","consent-participate");sect("AI use disclosure","ai-declaration");if not named{sect("Data availability","data-availability")}}
  if mode=="complete"{
    sect("Supplementary material","supplement");if available("code"){pagebreak(weak:true);codeblock()}
    if named{sect("Cover letter","cover-letter");sect("Badge disclosure","badge-disclosure");sect("Open science badge eligibility","badge-eligibility")}
  }else{
    if available("supplement"){notice([Supplementary material is supplied separately.])}
    if available("code"){notice([Source code is supplied separately.])}
    if named and available("cover-letter"){notice([Cover letter is supplied separately.])}
  }
}
