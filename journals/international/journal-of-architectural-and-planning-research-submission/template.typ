#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let safe(k)=s(if named{k}else{k+"-blind"})
  let head(label,v)=if has(v){heading(numbering:none,label);v;parbreak()}
  let pair(label,v)=if has(v){block([*#label:* #v])}
  let units(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v==u)+1)).join(",")
  set document(title:meta.title,author:authors.map(x=>x.name))
  set page(paper:g("paper_size",d:"us-letter"),margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:"1.1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:12pt)
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  set table(inset:4pt)
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let title()=block(above:0pt,below:15.6pt,sticky:true,align(center,strong(meta.title)))
  let title-page()={
    set par(first-line-indent:0pt)
    title()
    if named{
      block(authors.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      for x in authors{
        let vals=(x.at("email",default:""),x.at("address",default:""),x.at("present_address",default:""),x.at("orcid",default:""),x.at("note",default:"")).filter(has)
        if vals.len()>0{pair(if x.at("corresponding",default:false){[*Correspondence: *#x.name]}else{[#x.name]},vals.join("; "))}
      }
      pair([Postal address of corresponding author],g("correspondence_address"))
      head([Author positions],s("author-positions"))
      s("title-note");s("author-note")
    }
    pair([Running title],g("running_title"))
  }
  let front()={
    title()
    if has(s("abstract")){head([Abstract],s("abstract"))}
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let manuscript()={
    front()
    if has(s("body")){s("body")}
    s("figures");s("tables");head([Figure captions],s("figure-legends"))
    head([Appendix],s("appendix"))
    refs()
    if named{head([Acknowledgements],s("acknowledgements"));head([Author Contributions],s("author-contributions"))}
    head([Funding],safe("funding"))
    head([Competing Interests],safe("competing-interests"))
    head([Ethics Approval],safe("ethics"))
    head([Consent],safe("consent"))
    head([Data Availability],safe("data-availability"))
    head([AI Declaration],safe("ai-declaration"))
    if named{head([Author Biography],s("author-biography"))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="supplement"{title();heading(numbering:none)[Supplementary Material];s("supplementary")}
  else if mode=="cover-letter"{title();if named{s("cover-letter")}}
  else{
    if named{title-page();pagebreak(weak:true)}
    manuscript()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);head([Supplementary Material],s("supplementary"))}
      if named and has(s("cover-letter")){pagebreak(weak:true);head([Cover Letter],s("cover-letter"))}
    }else{
      if has(s("supplementary")){block(emph[Supplementary material is supplied separately.])}
      if named and has(s("cover-letter")){block(emph[Cover letter is supplied separately.])}
    }
  }
}
