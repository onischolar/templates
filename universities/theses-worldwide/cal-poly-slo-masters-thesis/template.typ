#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults
  let g(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,"",[],[ ])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join(", ")
  let degree=g("degree")
  let program=g("program")
  let date=[#g("month",d:"May") #g("year")]
  let margin=(top:1in,bottom:1in,left:if g("binding",d:false){1.5in}else{1in},right:1in)
  let w=if g("binding",d:false){432pt}else{468pt}
  let caps=upper(meta.title)
  let parts(x)=if x.has("children"){x.children.map(parts).flatten()}else{(x,)}
  let chapter(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
  let rows(k)=g(k).split("\n").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(ok)
  let member(x)={
    let cols=x.split("|").map(v=>v.replace(regex("^\\s+|\\s+$"),""))
    if cols.len()>1{[#cols.first()\ #cols.slice(1).join(" | ")]}else{x}
  }
  let small(c,at:center,space:13pt,after:0pt,keep:true)=block(width:100%,above:0pt,below:after,sticky:keep,{
    set par(first-line-indent:0pt,leading:space,spacing:space,justify:false)
    align(at,c)
  })
  set document(title:meta.title,author:names,description:g("subject"),keywords:meta.at("keywords",default:()))
  set text(font:latin-sans,size:10pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  show link:set text(fill:black)
  set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
  set page(paper:"us-letter",margin:margin,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:margin,numbering:none,header:none,footer:none,{
    small(caps)
    {
      set place(clearance:0pt)
      place(top+center,dy:185.4pt,small([A Thesis\
        Presented to\
        the Faculty of California Polytechnic State University,\
        San Luis Obispo],space:11.5pt))
      place(top+center,dy:339.4pt,small([In Partial Fulfillment\
        of the Requirements for the Degree\
        #degree #if ok(program){[in #program]}],space:11.5pt))
      place(top+center,dy:471.9pt,small([by\
        #who\
        #date],space:11.5pt))
    }
  })
  let folio(pattern)=context place(top+center,dx:if g("binding",d:false){-18pt}else{0pt},dy:0pt,counter(page).display(pattern))
  set page(numbering:"i",margin:(top:1in,bottom:1.25in,left:margin.left,right:1in),footer-descent:0pt,footer:folio("i"))
  counter(page).update(2)
  let main=ok(s("body")) or ok(s("appendix")) or ok(s("bibliography"))
  if main or ok(s("abstract")){
    block(height:100%,width:100%,breakable:false,align(bottom,pad(bottom:9pt,small([© #g("year")\
      #who\
      ALL RIGHTS RESERVED],keep:false))))
    pagebreak(weak:true)
  }
  set heading(numbering:none)
  let plain(t,role:[Plain],listed:false)=heading(level:1,numbering:none,outlined:listed,supplement:role,t)
  show heading: x=>{
    if x.level==1 and x.numbering!=none{
      pagebreak(weak:true)
      small([Chapter #counter(heading).display("1")],after:25pt)
      small(upper(x.body),after:33pt)
    }else{
      block(width:100%,above:if x.level>1 and x.numbering!=none{33pt}else{13pt},below:if x.level>1 and x.numbering!=none{33pt}else{13pt},sticky:true,{
        set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
        align(if x.level==1{center}else{left},x)
      })
    }
  }
  if main or ok(s("abstract")){
    plain([COMMITTEE MEMBERSHIP])
    v(47.9pt)
    let chair=rows("chair")
    let peers=rows("committee")
    let people=if blind{()}else{if chair.len()>0{(([COMMITTEE CHAIR:],member(chair.first())),)}else{()}+peers.map(x=>(([COMMITTEE MEMBER:]),member(x)))}
    let extra=calc.max(0,people.len() - 3)
    let between=calc.max(9pt,40pt - 8pt*extra)
    let record(row)=grid(columns:(w*0.38,1fr),column-gutter:16pt,align:left+top,
      small(row.first(),at:right,keep:false),small(row.last(),at:left,keep:false))
    record(([TITLE:],meta.title))
    v(between)
    record(([AUTHOR:],who))
    v(between)
    record(([DATE SUBMITTED:],date))
    if people.len()>0{v(calc.max(13pt,70pt - 8pt*extra))}
    for (i,row) in people.enumerate(){
      if i>0{v(between)}
      record(row)
    }
    pagebreak(weak:true)
  }
  if ok(s("abstract")){
    plain([ABSTRACT])
    small(meta.title,after:36pt)
    if ok(who){small(who,after:36pt)}
    s("abstract")
    let keys=meta.keywords_list
    if keys.len()>0{v(13pt);[Keywords: #keys.join(", ")]}
    pagebreak(weak:true)
  }
  if not blind and ok(s("acknowledgements")){
    plain(if g("one_acknowledgment",d:false){[ACKNOWLEDGMENT]}else{[ACKNOWLEDGMENTS]})
    v(23pt)
    s("acknowledgements")
    pagebreak(weak:true)
  }
  let tab=figure.where(kind:table,outlined:true)
  let fig=figure.where(kind:image,outlined:true)
  let tagged=heading.where(outlined:true)
  let app-count=if ok(s("appendix")){parts(s("appendix")).filter(chapter).len()}else{0}
  let entry(prefix,title,p,loc,indent:0pt)=block(width:100%,above:0pt,below:21.5pt,breakable:false,{
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
    pad(left:indent,grid(columns:(if prefix==[] {0pt}else{25.2pt},1fr,25pt),align:(left+top,left+top,right+bottom),
      link(loc,prefix),link(loc,[#title #box(width:1fr,repeat([.],gap:1.1pt))]),link(loc,p)))
  })
  let legend(tag:"")=grid(columns:(1fr,auto),align:(left,right),tag,[Page])
  let heading-page(x,fmt)=numbering(fmt,..counter(page).at(x.location()))
  if main or ok(s("abstract")){
    plain([TABLE OF CONTENTS])
    legend()
    v(21.5pt)
    context{
      let hs=query(tagged)
      for x in hs.filter(x=>x.supplement==[Front]){
        entry([],x.body,heading-page(x,"i"),x.location())
      }
      let ch=hs.filter(x=>x.supplement==[Chapter] and x.level<=3)
      if ch.len()>0{small([CHAPTER],at:left,after:21.5pt)}
      for x in ch{
        let n=numbering(x.numbering,..counter(heading).at(x.location()))
        entry(n,if x.level==1{upper(x.body)}else{x.body},heading-page(x,"1"),x.location(),indent:if x.level==1{0pt}else if x.level==2{10.8pt}else{25.2pt})
      }
      for x in hs.filter(x=>x.supplement==[End]){
        entry([],x.body,heading-page(x,"1"),x.location())
      }
      let aps=hs.filter(x=>x.supplement==[Appendix])
      if aps.len()>1{small([APPENDICES],at:left,after:21.5pt)}
      for (i,x) in aps.enumerate(){
        entry(if aps.len()>1{numbering("A.",i+1)}else{[]},if aps.len()==1{[APPENDIX]}else{x.body},heading-page(x,"1"),x.location(),indent:if aps.len()>1{10.8pt}else{0pt})
      }
    }
    pagebreak(weak:true)
    let listing(which,title,label)=context{
      let items=query(which)
      if items.len()>0{
        plain(title,role:[Front],listed:true)
        legend(tag:label)
        v(21.5pt)
        for x in items{
          entry(numbering("1.",..x.caption.counter.at(x.location())),x.caption.body,heading-page(x,"1"),x.location())
        }
        pagebreak(weak:true)
      }
    }
    listing(tab,[LIST OF TABLES],"Table")
    listing(fig,[LIST OF FIGURES],"Figure")
  }
  for (k,t) in (("symbols",[LIST OF SYMBOLS]),("abbreviations",[LIST OF ABBREVIATIONS]),("acronyms",[LIST OF ACRONYMS]),("nomenclature",[LIST OF NOMENCLATURE])){
    if ok(s(k)){plain(t,role:[Front],listed:true);s(k);pagebreak(weak:true)}
  }
  if main{
    set page(numbering:"1",footer-descent:0pt,footer:folio("1"))
    counter(page).update(1)
    set figure(gap:6pt)
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set block(breakable:true,above:23pt,below:23pt)
    show figure.where(kind:image): f=>context{
      let gap=text.size+par.leading
      if f.placement==none{block(above:gap,below:gap,f)}
      else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
    }
    show figure.caption: x=>block(width:100%,sticky:x.kind==table,{
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      align(if x.kind==table{left}else{center},[#x.supplement #x.counter.display(x.numbering). #x.body])
    })
    set table(align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if ok(s("body")){
      set par(spacing:33pt)
      set heading(supplement:[Chapter],numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
      counter(heading).update(0)
      s("body")
    }
    if ok(s("bibliography")){
      pagebreak(weak:true)
      {
      show heading.where(level:1):x=>small(x,at:left,after:21.5pt)
      plain([REFERENCES],role:[End],listed:true)
      }
      {
        render-bib(s("bibliography"),size:10pt,leading:1.5pt,hanging-indent:32.4pt,entry-spacing:21.5pt)
      }
    }
    if ok(s("appendix")){
      pagebreak(weak:true)
      let seq=parts(s("appendix"))
      let first=seq.position(chapter)
      if first!=none and first>0{
        let intro=seq.slice(0,first)
        let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
        seq=anchor+(seq.at(first),)+intro+seq.slice(first+1)
      }
      let i=0
      if app-count==0{plain([Appendix],role:[Appendix],listed:true)}
      for x in seq{
        if chapter(x){
          if i>0{pagebreak(weak:true)}
          i+=1
          {
            show heading.where(level:1): z=>{
              small(if app-count==1{[Appendix]}else{[Appendix #numbering("A",i)]},after:13pt)
              small(upper(z.body),after:36pt)
            }
            keep-label(x,plain(upper(x.body),role:[Appendix],listed:true))
          }
        }else{x}
      }
    }
  }
}
