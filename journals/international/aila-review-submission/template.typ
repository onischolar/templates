#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration","transparency","ai-methods"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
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
    align(right,str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:55.2pt,below:27.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:2):set block(above:27.6pt,below:15.6pt)
  show heading.where(level:3):set block(above:27.6pt,below:0pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):it=>emph([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let sect(t,k)=if available(k){head(t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",size:10pt,t))
  let titlepage()={
    title()
    if has(g("short_title")){block([Running title: #g("short_title")])}
    if named{
      let aff(x)=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let units=authors.map(aff).flatten().dedup()
      block(width:100%,align(center,authors.map(x=>{
        [#x.name#if units.len()>1{super(aff(x).map(u=>numbering("a",units.position(y=>y==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]
      }).join([, ])))
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(numbering("a",i+1))} #u]))}
      for x in authors{
        let details=(("Postal address",x.at("address",default:"")),("Present address",x.at("present_address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:"")))
        if x.at("corresponding",default:false) or details.any(z=>has(z.last())){
          block([#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}: #details.filter(z=>has(z.last())).map(z=>[#z.first(): #z.last()]).join([; ])])
        }
      }
      if ("author-note","prior-dissemination","funding","conflicts","author-contributions","ai-declaration","acknowledgements").any(available){
        head([Author Note]);s("author-note")
        for (label,k) in (("Prior dissemination","prior-dissemination"),("Funding","funding"),("Conflicts of interest","conflicts"),("Author contributions","author-contributions"),("Acknowledgments","acknowledgements"),("Generative AI disclosure","ai-declaration")){if available(k){block([#strong(label): #s(k)])}}
      }
    }
  }

  let has-abstract=available("abstract")
  let abs()={
    if has-abstract{head([Abstract]);{set par(first-line-indent:0pt);s("abstract")}}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true);head([References])
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bodyflow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let appendix()=if available("appendix"){
    pagebreak(weak:true);head([Appendix])
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)
    set figure(numbering:n=>[A#n]);bodyflow(s("appendix"))
  }
  let declarations()={
    sect("Ethics statement","ethics");sect("Informed consent","consent-participate")
    if not available("body"){sect("AI use in research methods","ai-methods")}
    sect("Data availability","data-availability")

  }
  if mode=="title"{titlepage();abs();return}
  if mode=="cover"{if named{titlepage();sect("Cover letter","cover-letter")};return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Source code","code");return}
  if mode=="complete"{titlepage();abs();pagebreak(weak:true);title()}else{if named{titlepage()}else{title()};abs()}
  if available("body"){
    
    let b=s("body");let p=if b.has("children"){b.children}else{(b,)}
    let m=p.position(x=>x.func()==heading and x.body in ([Method],[Methods],[Materials and Methods],[Materials and methods],[METHODS]))
    let stop=if m==none{none}else{range(m+1,p.len()).find(j=>p.at(j).func()==heading and p.at(j).at("depth",default:1)==1)}
    if available("ai-methods") and m!=none{let end=if stop==none{p.len()}else{stop};bodyflow(p.slice(0,end).join());heading(level:2)[AI use in research methods];s("ai-methods");bodyflow(p.slice(end).join())}else{bodyflow(b);sect("AI use in research methods","ai-methods")}

  }
  declarations()
  if not named{sect("Generative AI disclosure","ai-declaration")}
  refs();s("tables");s("figures");appendix()
  if mode=="complete"{sect("Supplementary material","supplement");sect("Source code","code");if named{sect("Cover letter","cover-letter")}}
  else if available("supplement") or available("code"){notice([Supplementary material is supplied separately.])}
}
