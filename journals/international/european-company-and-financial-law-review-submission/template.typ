#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","cover","cv","review-copy","supplement")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right,header:context{if counter(page).get().first()>1 and has(meta.title){grid(columns:(1fr,auto),text(size:10pt,if has(g("short_title")){g("short_title")}else{meta.title}),text(size:10pt,counter(page).display("1")))}else{align(right,text(size:10pt,counter(page).display("1")))}})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:4.7pt,spacing:4.7pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:4.7pt,justify:false)
  show heading:set text(size:12pt,weight:"regular",style:"italic")
  show heading:set block(width:100%,above:10pt,below:4.7pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt)
  set footnote.entry(gap:7pt,clearance:12pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,meta.title))}
  let sect(l,k)=if available(k){heading(numbering:none,outlined:false,l);s(k);parbreak()}
  let ident()=if named{
    if authors.len()>0 or available("author-note") or available("biography") or available("contact-details"){
      set par(first-line-indent:0pt)
      let details=authors.map(a=>{
        let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
        let extra=("department","location","address","phone","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
        [#a.name#if units.len()>0{[; #units.join("; ")]}#if extra.len()>0{[; #extra.join("; ")]}#if a.at("corresponding",default:false){[ (Corresponding author)]}]
      }).join([; ])
      block(width:100%,above:6pt,below:6pt,[#authors.map(a=>a.name).join(", ")#footnote(numbering:"*",[#details#if available("author-note"){[. #s("author-note")]}#if available("biography"){[. #s("biography")]}#if available("contact-details"){[. #s("contact-details")]}])])
      counter(footnote).update(0)
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let front()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let private()=if named{
    sect("Acknowledgments","acknowledgements")
    sect("Funding","funding")
    sect("Competing interests","conflicts")
    sect("Author contributions","author-contributions")
    sect("AI use disclosure","ai-disclosure")
    sect("AI use statement","ai-declaration")
  }
  let public()={
    sect("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("Data access restrictions",if named{"data-restriction"}else{"data-restriction-blind"})
  }
  let manual()=if available("bib_manual"){
    heading(numbering:none,outlined:false)[Additional references]
    s("bib_manual")
  }
  if mode=="title"{title();ident();front();if named{private();public()}}
  else if mode=="abstract"{title();front()}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="cv"{if named{title();ident();sect("Curriculum vitae and recent publications","curriculum-vitae")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");public();manual()}
  else{
    title()
    ident()
    front()
    if available("body"){context{if query(heading.where(outlined:true)).len()>0{outline(title:[Contents],depth:6,indent:auto,target:heading.where(outlined:true));v(8pt,weak:true)}}}
    s("body")
    s("tables")
    s("figures")
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    private()
    if not named{sect("AI use disclosure","ai-disclosure-blind");sect("AI use statement","ai-declaration-blind")}
    public()
    manual()
    if available("appendix"){pagebreak(weak:true);counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set heading(numbering:"A.1");set figure(numbering:n=>"A."+str(n));let a=s("appendix");if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]};a}
    if mode=="review-copy"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and ("cover-letter","response-to-reviewers","curriculum-vitae").any(available){
        pagebreak(weak:true)
        sect("Cover letter","cover-letter")
        sect("Response to reviewers","response-to-reviewers")
        sect("Curriculum vitae","curriculum-vitae")
      }
    }else{
      if available("supplement"){block(width:100%,text(size:10pt,style:"italic",[Supporting material is supplied separately.]))}
      if named and ("cover-letter","curriculum-vitae").any(available){block(width:100%,text(size:10pt,style:"italic",[Cover letter and curriculum vitae are supplied separately.]))}
    }
  }
}
