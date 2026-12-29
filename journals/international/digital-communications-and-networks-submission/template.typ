#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let a=if meta.is_blind{()}else{meta.authors}
  let mode=g("document_part",d:"main")
  let logos=mode=="main" or mode=="complete"
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let mark(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  set document(title:meta.title,author:a.map(x=>x.name))
  let short-title=if has(g("short_title")){g("short_title")}else{meta.title}
  let masthead=pdf.artifact({
    place(top+left,dx:20.9mm,dy:11.1mm,text(size:8pt)[Digital Communications and Networks (DCN)])
    place(top+left,dx:20.9mm,dy:15.2mm,line(length:111.9mm,stroke:1.85pt))
    place(top+left,dx:20.9mm,dy:16.75mm,image("elsevier-logo-3p.png",width:18.9mm,alt:"Elsevier logo"))
    place(top+left,dx:79.5mm,dy:17.2mm,image("SDlogo-3p.png",width:59.7mm,alt:"Available online at ScienceDirect"))
    place(top+left,dx:81.3mm,dy:36.0mm,text(size:8pt)[journal homepage: www.elsevier.com/locate/dcan])
    place(top+left,dx:177.2mm,dy:16.75mm,image("DCN-logo-3p.png",width:18.9mm,alt:"Digital Communications and Networks journal cover"))
    place(top+left,dx:20.9mm,dy:43.5mm,line(length:160.5mm,stroke:4.5pt))
  })
  set page(paper:"a4",margin:(inside:12.5mm,outside:11.5mm,top:19mm,bottom:19mm),columns:2,
    header:context if here().page()>1 and logos{
      let even=calc.even(here().page())
      pdf.artifact(grid(columns:if even{(1fr,4fr)}else{(4fr,1fr)},align:if even{(left,right)}else{(left,right)},
        ..(if even{(counter(page).display("1"),text(style:"italic",if a.len()>0{a.first().name+if a.len()>1{[ et al.]}else{[]}}else{[]}))}else{(text(style:"italic",short-title),counter(page).display("1"))}).map(x=>text(size:8pt,x))))
    },background:context if logos and here().page()==1 {masthead})
  set columns(gutter:6mm)
  set text(font:latin-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:10pt,all:true),leading:2pt,spacing:2pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:9pt,weight:"bold")
  show heading:set block(above:16pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)):set text(size:9pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:cap=>block(width:100%,sticky:cap.kind==table,layout(sz=>{
    let n=if cap.numbering==none{[]}else{[#strong[#cap.supplement #cap.counter.display(cap.numbering)]]}
    if cap.kind==table{align(left,[#n #linebreak()#cap.body])}
    else{let c=[#n. #cap.body];align(if measure(c).width <= sz.width{center}else{left},c)}
  }))
  set table(stroke:(x:none,y:.4pt),inset:(x:3pt,y:3pt))
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=if ap.has("children"){ap.children}else{(ap,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(above:16pt,below:8pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,stop).join()
      }
    }
  }
  let front={
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    v(31.5mm)
    block(width:100%,text(size:17.2pt,meta.title))
    if a.len()>0{
      v(13mm)
      block(width:100%,text(size:13pt,a.map(x=>[#x.name#if x.at("corresponding",default:false){super("*")}#if mark(x)!=""{super(mark(x))}]).join(", ")))
      v(5pt)
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:8pt,style:"italic",[#super(numbering("a",i+1)) #u.name]))}
    }
    if has(s("abstract")) or meta.keywords_list.len()>0{
      v(26pt)
      line(length:100%,stroke:.4pt)
      if has(s("abstract")){
        block(above:8pt,below:8pt,strong[Abstract])
        set par(first-line-indent:(amount:10pt,all:true),justify:true,leading:1.8pt)
        s("abstract")
      }
      if meta.keywords_list.len()>0{
        block(above:8pt,below:4pt,text(style:"italic")[KEYWORDS:])
        set par(first-line-indent:0pt,justify:false,leading:1.8pt)
        meta.keywords_list.join("; ")
      }
      v(7pt)
      line(length:100%,stroke:.4pt)
    }
    v(12pt)
  }
  let contacts={
    for x in a{
      let mail=x.at("email",default:"")
      let note=x.at("note",default:"")
      if has(mail) or has(note) or x.at("corresponding",default:false){
        footnote(numbering:n=>"",[#if x.at("corresponding",default:false){[\* ]}#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}#if has(mail){[, #mail]}#if has(note){[. #note]}])
      }
    }
    if has(s("abbreviations")){footnote(numbering:n=>"",s("abbreviations"))}
  }
  if mode=="supplement" or mode=="highlights" or mode=="graphical-abstract" or mode=="reviewer-response"{
    set page(columns:1,margin:25mm,header:none,background:none)
    if mode=="supplement"{sec("supplementary",[Supplementary material]);bib()}
    if mode=="highlights"{sec("highlights",[Highlights])}
    if mode=="graphical-abstract"{sec("graphical-abstract",[Graphical abstract])}
    if mode=="reviewer-response"{sec("reviewer-response",[Response to reviewers])}
    return
  }
  context{
    if measure(front,width:186mm).height>160mm{
      set page(columns:1)
      front
      block(height:0pt,above:0pt,below:0pt,contacts)
    }else{
      place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
      block(height:0pt,above:0pt,below:0pt,contacts)
    }
  }
  counter(footnote).update(0)
  s("body")
  sec("tables",[Tables])
  sec("figures",[Figures])
  appendix()
  if not meta.is_blind{sec("author-contributions",[CRediT authorship contribution statement]);sec("funding",[Funding]);sec("competing-interests",[Declaration of competing interest])}
  sec(if meta.is_blind{"data-availability-blind"}else{"data-availability"},[Data availability])
  sec(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"},[Declaration of generative AI and AI-assisted technologies])
  if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
  bib()
  if not meta.is_blind{sec("author-biographies",[Author biographies])}
  sec("figure-legends",[Figure captions])
  for (k,label) in (("highlights",[Highlights]),("graphical-abstract",[Graphical abstract]),("supplementary",[Supplementary material]),("reviewer-response",[Response to reviewers])){
    if has(s(k)){
      if mode=="complete"{pagebreak(weak:true);sec(k,label)}
      else{block(above:5pt,text(style:"italic",[#label supplied separately.]))}
    }
  }
}
