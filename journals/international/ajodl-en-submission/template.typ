#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("genai-disclosure": slots.at("genai-disclosure-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let au=if blind{()}else{meta.at("authors",default:())}
  let pitch=12.65pt
  let lead=pitch - 11pt
  let flat(c)={set par(first-line-indent:0pt);c}
  let has(x)=x!=none and x!=""
  let face=latin-sans.slice(1)
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:none,footer:context align(center,text(font:face,size:9pt,[-#counter(page).display("1")-])),footer-descent:25.1pt)
  set text(font:face,lang:"en",region:"GB",fill:black,size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:(amount:.5in,all:true))
  show link:set text(fill:black)
  place(top+left,dy:-29.25pt,image("ajodl-logo.png",width:75.75pt,alt:"ASEAN Journal of Open and Distance Learning"))
  place(top+right,dy:-21.55pt,align(right,flat(text(size:9pt,[ASEAN Journal of Open and Distance Learning (AJODL)\ https://ajodl.oum.edu.my/]))))
  place(top+left,dy:-31.5pt,line(length:100%,stroke:(paint:rgb("#203a70"),thickness:.5pt)))
  place(top+left,dy:16.5pt,line(length:100%,stroke:(paint:rgb("#203a70"),thickness:.5pt)))
  v(54pt)
  block(width:100%,above:0pt,below:pitch,sticky:true,align(center,flat(text(size:14pt,weight:"bold",meta.title))))
  if au.len()>0 {
    let unit-label(u)={let en=u.at("name_en",default:"");if has(en){en}else{u.at("name",default:"")}}
    let units(a)=a.at("affiliation_list",default:()).map(unit-label).filter(has).dedup()
    let all-units=au.map(units).flatten().dedup()
    let mark(a)={
      let ids=units(a).map(u=>str(1+all-units.position(x=>x==u))).join(",")
      ids+(if a.at("corresponding",default:false)==true{"*"}else{""})
    }
    let lines=au.map(a=>[#a.name#if mark(a)!=""{super(mark(a))}])
    let line=if lines.len()<=1{lines.join()}else{[#lines.slice(0,lines.len() - 1).join([, ]) and #lines.last()]}
    block(width:100%,above:0pt,below:pitch,sticky:true,align(center,flat(line)))
    if all-units.len()>0{
      block(width:100%,above:0pt,below:lead,align(left,flat(all-units.enumerate().map(((i,u))=>[#super(str(i+1)) #u]).join(linebreak()))))
    }
    let contacts=au.filter(a=>a.at("corresponding",default:false)==true).map(a=>a.at("email",default:"")).filter(has).dedup()
    if contacts.len()>0{block(width:100%,above:lead,below:pitch,align(left,flat([\*Corresponding author: #contacts.join("; ")])))}
  }
  let primary(t)=block(width:100%,above:pitch,below:lead,sticky:true,align(center,flat(text(size:11pt,weight:"bold",t))))
  if s("abstract")!=[] {primary([Abstract]);flat(emph(s("abstract")))}
  let kws=meta.at("keywords_list",default:())
  if kws.len()>0{block(width:100%,above:pitch,below:pitch,sticky:true,pad(left:14.2pt,flat([_Keywords_: #kws.join(", ")])))}
  set heading(numbering:(..n)=>n.pos().map(str).join(".")+".")
  show heading:it=>context{
    let prefix=if it.numbering==none{[]}else{[#counter(heading).display(it.numbering)#h(.4em)]}
    let content=[#prefix#it.body]
    if it.level==1{primary(content)}
    else if it.level<=3{block(width:100%,above:pitch,below:lead,sticky:true,align(left,flat(text(size:11pt,weight:"bold",style:if it.level==3{"italic"}else{"normal"},content))))}
    else{[#text(size:11pt,weight:"bold",style:if it.level>=5{"italic"}else{"normal"},[#content.]) ]}
  }
  set math.equation(numbering:"(1)",number-align:right+horizon)
  set figure(gap:4pt)
  set figure.caption(position:top,separator:[])
  show figure.caption:it=>align(left,flat({
    set text(size:10pt)
    set par(leading:1.5pt,spacing:1.5pt)
    strong([#it.supplement #context it.counter.display(it.numbering)])
    linebreak();emph(it.body)
  }))
  show figure.where(kind:image):it=>context{
    if it.placement==none{block(above:pitch,below:pitch,it)}
    else{set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set block(above:pitch,below:pitch,breakable:true)
  set table(align:left+top,inset:(x:4pt,y:2pt),stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.5pt}))
  show table:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:false)
  show table:set text(size:10pt)
  show table:it=>align(center,block(breakable:true,stroke:(bottom:.8pt),it))
  show figure.where(kind:table):f=>context {
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true);f.body}
      })
    }else{f}
  }
  let body=slots.body
  let seq=body.fields().at("children",default:(body,))
  let i=0
  while i < seq.len() {
    let x=seq.at(i)
    if x.func()==heading and x.depth>=4 and seq.at(i+1,default:[]).func()==parbreak {
      let j=i+2
      while j < seq.len() and seq.at(j).func()!=parbreak and seq.at(j).func()!=heading {j+=1}
      let tail=seq.slice(i+2,j).join()
      block(width:100%,above:pitch,below:lead,{
        set text(size:12pt)
        set par(first-line-indent:(amount:.5in,all:true),leading:1.8pt,spacing:1.8pt,justify:false)
        h(.5in);x;tail
      })
      i=j
    }else{x;i+=1}
  }
  if s("conclusion")!=[] {let section-content=s("conclusion")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);show heading: hd => primary(hd.body);it}}else{it}
      }
    } else { primary([Conclusion]);s("conclusion") }}
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    block(width:100%,above:pitch,below:lead,sticky:true,flat(text(size:10pt,weight:"bold",[References])))
    set par(justify:true)
    render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:10mm)
  }
  let note(k,title)=if s(k)!=[]{block(width:100%,above:pitch,below:lead,flat(text(size:10pt,[#strong(title): #s(k)])))}
  if not blind {
    note("funding",[Funding]);note("acknowledgements",[Acknowledgement]);note("conflicts",[Conflict of Interest Statement]);note("author-contributions",[Author Contributions Statement])
  }
  note("data-availability",[Data Availability Statement / Supplementary Data])
  note("genai-disclosure",[AI Use Statement])
  if blind{note("ethics-review",[Ethics Statement])}else if s("ethics")!=[]{note("ethics",[Ethics Statement])}else{note("ethics-review",[Ethics Statement])}
}
