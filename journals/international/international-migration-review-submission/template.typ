#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("complete", "manuscript",)
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:12pt,spacing:15.6pt)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set block(width:100%,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(c)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",c))
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let a=s("appendix")
    let ch=if a.has("children"){a.children}else{(a,)}
    let cuts=range(ch.len()).filter(i=>ch.at(i).func()==heading and ch.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:ch.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>block(width:100%,above:18pt,below:12pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        ch.slice(start,end).join()
      }
    }
  }
  let online()={
    title(t:[Online Appendix])
    title()
    if not available("appendix") and not available("supplement"){s("body")}
    appendix()
    sect("Supplementary material","supplement")
  }
  if mode=="appendix"{online();refs()}
  else{
    title()
    if named{
      set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
      for a in people{
        block(width:100%,sticky:true,strong(a.name))
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
        if units.len()>0{block(units.join("; "))}
        if has(a.at("email",default:"")){block(a.email)}
        if a.at("corresponding",default:false){block([Corresponding author])}
      }
    }
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:10pt,below:10pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    s("body")
    if named{
      for (lab,k) in (("Author note","author-note"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Conflict of interest","conflicts"),("Data availability","data-availability"),("Ethics","ethics"),("Author contributions","author-contributions")){sect(lab,k)}
    }
    refs()
    if mode=="complete"{
      if available("appendix") or available("supplement"){pagebreak(weak:true);online()}
    }else if available("appendix") or available("supplement"){notice([Appendices and supplementary materials are not included in this manuscript. Select Separate online appendix to export them together.])}
  }
}
