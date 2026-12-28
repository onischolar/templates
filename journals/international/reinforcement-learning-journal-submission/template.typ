#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let aa=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:none)
  let addr(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let aff=aa.map(addr).flatten().dedup()
  let mail=aa.map(a=>a.at("email",default:"")).filter(x=>x!="").dedup()
  let geo=(x:1.5in,y:1in)
  let warning=[In submission -- Do not distribute]
  let linehead(c)={text(size:10pt,c);v(3pt);line(length:100%,stroke:.4pt)}
  let title(c)=block(width:100%,{
    set par(justify:false,leading:4pt,spacing:4pt,first-line-indent:0pt)
    text(size:16pt,weight:"bold",top-edge:.86em,bottom-edge:.14em,c)
  })
  let slate(c,data)=block(width:100%,inset:10pt,radius:2mm,fill:rgb("#F1F4F7"),breakable:true,{
    set par(first-line-indent:0pt,justify:true,leading:3pt,spacing:4pt)
    align(center,text(size:14pt,weight:"bold",c))
    v(3pt);data
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:.75em,bottom-edge:.15em)
  set par(justify:true,leading:2pt,spacing:4pt,first-line-indent:0pt)
  set page(paper:"us-letter",margin:geo,header:if blind{linehead(grid(columns:(1fr,auto),warning,strong[| Cover Page]))}else{none},footer:none)
  align(center,title(meta.title))
  v(10pt)
  if blind{align(center)[*Anonymous authors*\ Paper under double-blind review]}
  else if aa.len()>0{align(center,text(size:12pt,weight:"bold",aa.map(a=>a.name).join(", ")))}
  if meta.keywords_list.len()>0{v(10pt);align(center)[*Keywords:* #meta.keywords_list.join(", ")]}
  v(20pt)
  let summary=if s("summary") not in (none,[]){s("summary")}else{s("abstract")}
  if summary not in (none,[]){slate([Summary],summary)}
  if s("contributions") not in (none,[]){v(14pt);slate([Contribution(s)],s("contributions"))}
  pagebreak(weak:true)
  let running=meta.at("running_title",default:meta.title)
  let running=if running in (none,""){meta.title}else{running}
  set page(header:context if blind{
      linehead(if calc.odd(counter(page).get().first()){running}else{warning})
    }, footer:context if blind{align(center,counter(page).display("1"))})
  counter(page).update(1)
  v(10pt)
  title(meta.title)
  v(10pt)
  if blind{[*Anonymous authors*\ Paper under double-blind review]}
  else{
    if aa.len()>0{
      text(size:12pt,weight:"bold",aa.map(a=>[
        #a.name#if addr(a).len()>0{super(addr(a).map(u=>str(aff.position(x=>x==u)+1)).join(","))}
      ]).join([, ]))
      parbreak()
    }
    if mail.len()>0{text(font:mono-stack,size:9pt,mail.join(", "));parbreak()}
    if aff.len()>0{aff.enumerate().map(((i,u))=>[#super(str(i+1))#h(.25em)#u]).join(linebreak());parbreak()}
  }
  v(9pt)
  show link:set text(fill:rgb("#0000b3"))
  set par.line(numbering:n=>text(font:latin-sans,size:8pt,fill:luma(150),str(n))) if blind
  if s("abstract") not in (none,[]){
    align(center,text(size:12pt,weight:"bold")[Abstract])
    block(width:100%,inset:(x:.5in),slots.abstract)
  }
  set heading(numbering:"1.1")
  show heading:set text(font:latin-serif,size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set block(above:9pt,below:5pt)
  show heading:set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  show footnote.entry:set text(size:9pt)
  slots.body
  if not blind and s("acknowledgements") not in (none,[]){heading(numbering:none,[Acknowledgments]);s("acknowledgements")}
  if s("bibliography") not in (none,[]){heading(numbering:none,[References]);render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:4pt)}
  if s("appendix") not in (none,[]){
    pagebreak(weak:true)
    title([Supplementary Materials])
    line(length:100%,stroke:.4pt)
    v(11pt);counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    s("appendix")
  }
}
