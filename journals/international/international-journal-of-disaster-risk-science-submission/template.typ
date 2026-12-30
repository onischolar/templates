#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=m("document_part",d:"main")
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,leading:1.8pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt)
  set figure.caption(separator:[ ])
  set table(align:left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:12pt,weight:"bold",meta.title))}
  let sec(label,k,required:false)=if required or has(s(k)){heading(numbering:none,label);if has(s(k)){s(k);parbreak()}}
  let identity()=if named and au.len()>0{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let affs=au.map(units).flatten().dedup()
    block(width:100%,below:6pt,sticky:true,au.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(str(i+1)) #u])}
    for a in au{
      if a.at("corresponding",default:false){block([*Corresponding author:* #a.name])}
      for (label,v) in (([Mailing address],a.at("address",default:"")),([Email],a.at("email",default:"")),([ORCID],a.at("orcid",default:"")),([Present address],a.at("present_address",default:""))){
        if has(v){block([#a.name, #label: #v])}
      }
    }
    if has(m("correspondence_address")){block([Correspondence address: #m("correspondence_address")])}
    if has(m("correspondence_phone")){block([Correspondence telephone: #m("correspondence_phone")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])
    }
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let private-sections()=if named{
    sec([Acknowledgments],"acknowledgements")
    sec([Funding],"funding")
    sec([Authors' contributions],"author-contributions")
    sec([Declaration of competing interests],"competing-interests")
    if not has(s("competing-interests")) and m("no_conflict",d:false){[The authors declare no competing interests.];parbreak()}
    sec([Data availability],"data-availability")
    sec([AI declaration],"ai-declaration")
    sec([Submission disclaimer],"disclaimer")
  }
  let title-page()={
    title();identity()
    block([Word count (including references): #m("word_count")])
    private-sections()
  }
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{title();identity();if named{sec([Cover letter],"cover-letter");sec([Submission disclaimer],"disclaimer")};return}
  if mode=="appendix-review"{title();appendix();return}
  if mode=="supplement-review"{title();sec([Supplementary material],"supplement");return}
  if mode=="complete"{
    title-page()
    if ("abstract","body","figures","tables","bibliography","bib_manual","appendix","supplement","cover-letter").any(k=>has(s(k))) or meta.keywords_list.len()>0{pagebreak(weak:true)}else{return}
  }
  title()
  if mode=="main"{identity()}
  sec([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  s("body");s("figures");s("tables")
  if mode=="main"{
    if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("author-contributions")) or has(s("disclaimer")) or has(s("competing-interests")) or has(s("data-availability")) or has(s("ai-declaration")) or m("no_conflict",d:false)){
      block([Author declarations and acknowledgments are supplied on the separate title page.])
    }
    if not named{
      sec([Declaration of competing interests],"competing-interests-blind")
      sec([Data availability],"data-availability-blind")
      sec([AI declaration],"ai-declaration-blind")
    }
    if has(s("appendix")){block([Appendices are not accepted in this journal's submission.])}
    if has(s("supplement")){block([Supplementary content is available in the supplementary review copy.])}
  }
  refs()
  if mode=="complete"{
    if not named{sec([Declaration of competing interests],"competing-interests-blind");sec([Data availability],"data-availability-blind");sec([AI declaration],"ai-declaration-blind")}
    if has(s("appendix")){block([Appendix content for review; not accepted in the journal's submission.]);appendix()}
    sec([Supplementary material],"supplement")
    if named{sec([Cover letter],"cover-letter")}
  }
}
