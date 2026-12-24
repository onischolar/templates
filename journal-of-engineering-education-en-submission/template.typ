#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")={let v=meta.at(k,default:d);if v==none or v==""{d}else{v}}
  let part=g("document_part",d:"complete")
  let blind=meta.at("is_blind",default:false) or part=="manuscript"
  let au=if blind{()}else{meta.at("authors",default:())}
  let cover=not blind and part!="manuscript"
  let review=g("article_type")=="review"
  let pitch=27.6pt
  let lead=pitch - 12pt
  let flat(c)={set par(first-line-indent:0pt,justify:false);c}
  let trimhead(x)=x.matches(regex(".")).slice(0,calc.min(x.matches(regex(".")).len(),50)).map(m=>m.text).join()
  let running=trimhead(upper(g("running_title",d:meta.title)))
  set document(title:meta.title,author:au.map(a=>a.name))
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US",fill:black)
  set page(paper:"us-letter",margin:1in,header-ascent:36pt,footer:none,header:context{
    flat(grid(columns:(1fr,auto),running,counter(page).display("1")))
  })
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  show link:set text(fill:black)
  let centered(c)=block(width:100%,above:lead,below:lead,sticky:true,align(center,flat(text(size:12pt,weight:"bold",c))))
  let lefthead(c)=block(width:100%,above:lead,below:lead,sticky:true,align(left,flat(text(size:12pt,weight:"bold",c))))
  let next()=pagebreak(weak:true)
  let has(x)=x!=none and x!=""
  if cover {
    v(3*pitch)
    centered(meta.title)
    let label-unit(u)={let en=u.at("name_en",default:"");if has(en){en}else{u.at("name",default:"")}}
    let units(a)=a.at("affiliation_list",default:()).map(label-unit).filter(has).dedup()
    let uniq=au.map(units).flatten().dedup()
    let letters(a)=units(a).map(u=>numbering("a",1+uniq.position(x=>x==u))).join(",")
    let lines=au.map(a=>[#a.name#if letters(a)!=""{super(letters(a))}])
    let byline=if lines.len()<=1 {lines.join()} else if lines.len()==2 {[#lines.first() and #lines.last()]} else {[#lines.slice(0,lines.len() - 1).join([, ]), and #lines.last()]}
    if au.len()>0{block(width:100%,below:lead,align(center,flat(byline)))}
    for (i,u) in uniq.enumerate(){block(width:100%,below:lead,align(center,flat([#super(numbering("a",i+1)) #u])))}
    let orcids=au.filter(a=>has(a.at("orcid",default:"")))
    if orcids.len()>0{
      v(lead);centered([ORCID])
      for a in orcids{flat([#a.name: #a.orcid]);parbreak()}
    }
    let correspondents=au.filter(a=>a.at("corresponding",default:false)==true and has(a.at("email",default:"")))
    if s("correspondence")!=[]{lefthead([Correspondence]);s("correspondence")}
    else if correspondents.len()>0{lefthead([Correspondence]);for a in correspondents{flat([#a.name — #a.email]);parbreak()}}
    for (k,h) in (("acknowledgements",[Acknowledgements]),("author-bio",[Author Biographies]),("conflicts",[Conflict of Interest Statement])){
      if s(k)!=[]{lefthead(h);s(k)}
    }
  }
  if part!="title" or blind {
    if cover{next()}
    centered(meta.title)
    let abs=(("abstract-background",[Background]),("abstract-purpose",if review{[Purpose]}else{[Purpose/Hypothesis(es)]}),("abstract-method",if review{[Scope/Method]}else{[Design/Method]}),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    let structured=abs.any(z=>s(z.first())!=[])
    if structured or s("abstract")!=[]{
      centered([Abstract])
      if structured{for (k,t) in abs{if s(k)!=[]{block(width:100%,above:lead,below:lead,flat([#strong(t): #s(k)]))}}}
      else{flat(s("abstract"))}
    }
    let kws=meta.at("keywords_list",default:())
    if kws.len()>0{block(width:100%,above:lead,below:lead,pad(left:.5in,flat([_Keywords:_ #kws.join(", ")])))}
    if structured or s("abstract")!=[] or kws.len()>0{next();centered(meta.title)}
    set heading(numbering:none)
    show heading:it=>{
      let t=text(size:12pt,weight:"bold",style:if it.level==3 or it.level>=5{"italic"}else{"normal"},it.body)
      if it.level==1{centered(t)}
      else if it.level<=3{block(width:100%,above:lead,below:lead,sticky:true,align(left,flat(t)))}
      else{[#t. ]}
    }
    set figure.caption(position:top,separator:[])
    show figure.caption:it=>align(left,flat({
      strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak();emph(it.body)
    }))
    show figure.where(kind:image):it=>context{
      if it.placement==none{block(above:pitch,below:pitch,it)}
      else{set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));it}
    }
    show figure.where(kind:table):set block(above:pitch,below:pitch,breakable:true)
    set table(align:left+top,inset:(x:5pt,y:3pt),stroke:(_,y)=>(top:if y==0{.8pt}else{none},bottom:if y==0{.5pt}else{none}))
    show table:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
    show table:it=>align(center,block(breakable:true,stroke:(bottom:.8pt),it))
    let body=slots.body
    let seq=body.fields().at("children",default:(body,))
    let i=0
    while i < seq.len() {
      let x=seq.at(i)
      if x.func()==heading and x.depth>=4 and seq.at(i+1,default:[]).func()==parbreak {
        let j=i+2
        while j < seq.len() and seq.at(j).func()!=parbreak and seq.at(j).func()!=heading {j+=1}
        let tail=seq.slice(i+2,j).join()
        block(width:100%,above:lead,below:lead,{h(.5in);x;tail})
        i=j
      }else{x;i+=1}
    }
    if s("genai-disclosure")!=[]{centered([Statement on Artificial Intelligence]);s("genai-disclosure")}
    if (slots.at("bibliography", default: none) not in (none, [], [ ])){next();centered([References]);render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    if s("appendix")!=[]{next();centered([Appendix]);s("appendix")}
  }
}
