#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 show: oni-figures
 let s(k)=slots.at(k,default:none)
 let has(x)=x not in (none,"",[],[ ],())
 let title=meta.at("title",default:"")
 let blue=rgb("#18657c")
 let working=meta.at("document_part",default:"preproposal")=="working"
 set document(title:if has(title){title}else{"Pre-application form: SSH Open Competition Expand 2026"},author:())
 set page(paper:"a4",margin:25mm,numbering:none)
 set text(font:("Calibri",)+latin-sans,size:10pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
 set par(leading:2pt,spacing:5pt,justify:false)
 set heading(numbering:none,outlined:false)
 show heading:set text(size:10pt,weight:"bold")
 show heading:set block(above:12pt,below:6pt,sticky:true)
 show link:it=>if type(it.dest)==str{it.body}else{it}
 set figure(gap:8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:set par(leading:3pt,justify:false)
 set table(align:left+top)
 show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
 let main(t)=heading(level:1,text(size:24pt,fill:blue,t))
 let sub(t)=heading(level:2,text(size:18pt,fill:blue,t))
 let small(t)=heading(level:3,text(size:10pt,fill:blue,t))
 let text-of(k)=if has(s(k)){s(k);parbreak()}
 let filled=("research-description","body","team","budget-estimation","budget-requirements","budget-motivation").any(k=>has(s(k)))
 let bib=has(s("bibliography")) or s("bib_manual")!=none or slots.at("bib_entries",default:()).len()>0
 if not working {text(size:18pt,weight:"bold",fill:blue)[Pre-application form: SSH Open Competition Expand 2026];parbreak()}
 main("General information")
 sub("NWO domain")
 text-of("nwo-domain")
 sub("Title of research proposal")
 if has(title){title;parbreak()}
 sub("Scientific summary of research proposal")
 text-of("abstract")
 if filled{
   if not working {pagebreak(weak:true)}
   main("Research proposal")
   sub("Description of proposed research")
   text-of("research-description")
   if has(s("body")){set heading(offset:2);s("body");parbreak()}
   sub("Quality and appropriateness of the research team")
   text-of("team")
   sub("Appropriateness of the requested budget")
   small("Estimation of the total project budget")
   text-of("budget-estimation")
   small("Budget requirements")
   text-of("budget-requirements")
   small("Motivation of the requested budget")
   text-of("budget-motivation")
 }
 if bib{
   if not working{pagebreak(weak:true)}
   main("Literature references")
   show link:it=>it
   render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:5pt)
 }
}
