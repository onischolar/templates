#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k,d:[])={let v=slots.at(k,default:d);if v==none{d}else{v}}
  let has(v)=v!=[] and v!=[ ] and v!="" and v!=none
  let title=m("title")
  let blind=m("is_blind",d:false)
  let names=if blind{()}else{m("authors",d:()).map(p=>p.at("name",default:"")).filter(has)}
  let kind=m("kind",d:"masters")
  let graduate=kind!="masters"
  let work=if graduate{ "DISSERTATION" }else{ "THESIS" }
  let director=if graduate{[DOCTORAL DIRECTOR:]}else{[THESIS DIRECTOR:]}
  let f=latin-serif.slice(0,3)
  let pitch=27.6pt
  let gap=pitch - 12pt
  let text12(t,leading:gap,w:"regular",italic:false)={
    set text(font:f,size:12pt,weight:w,style:if italic{"italic"}else{"normal"},top-edge:12pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
    t
  }
  let cover-row(t,a:center)=block(width:100%,above:0pt,below:0pt,align(a,text12(t)))
  let cv=t=>{cover-row(t);v(gap)}
  let blank=v(pitch)
  let flip()=pagebreak(weak:true)
  set document(title:title,author:names)
  set text(font:f,size:12pt,lang:"en",region:"US",top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
  set page(paper:"us-letter",margin:1in,header:none,footer-descent:24pt,
    footer:context if here().page()>1{align(center,text12(counter(page).display("1")))})
  {
    set align(center)
    cv([NORTHERN ILLINOIS UNIVERSITY])
    cv([DE KALB, ILLINOIS])
    blank
    cv([#upper(m("month",d:"may")) #m("year")])
    blank
    cv(upper(title))
    blank
    if not blind and names.len()>0 {
      cv([BY]);cv(upper(names.join(", ")))
      if has(m("year")) {cv([© #m("year") #names.join(", ")])}
      blank
    }
    cv([A #work SUBMITTED TO THE GRADUATE SCHOOL])
    cv([IN PARTIAL FULFILLMENT OF THE REQUIREMENTS])
    cv([FOR THE DEGREE])
    cv(upper(m("degree",d:if graduate{"Doctor of Philosophy"}else{"Master of Science"})))
    blank
    if has(m("department")){cv(upper(m("department")));blank}
    if not blind and has(m("director")) {
      cover-row(director,a:left)
      v(gap)
      block(width:100%,above:0pt,below:0pt,inset:(left:36pt),align(left,text12(upper(m("director")))))
    }
  }
  flip()
  set heading(numbering:none)
  show link:set text(fill:black)
  show heading: v=>{
    let l=v.level
    let w="bold"
    if l>=5{text12(v.body,w:w,italic:l>=6)}
    else{
      block(width:100%,above:0pt,below:gap,sticky:true,
        align(if l <= 2{center}else{left},text12(v.body,w:w,italic:l==4)))
    }
  }
  let sec(t)=heading(level:1,numbering:none,t)
  let outline-items(sel,dep:6)={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:gap,justify:false)
    show outline.entry: row=>context{
      let target=row.element.location()
      let start=if row.element.func()==figure{
        [#row.element.supplement #numbering(row.element.numbering,..counter(figure.where(kind:row.element.kind)).at(target)): ]
      }else{[]}
      let at=calc.min(18pt*(row.level - 1),90pt)
      block(width:100%,above:0pt,below:gap,breakable:false,
        pad(left:at,link(target,[#start#row.body()#h(4pt)#box(width:1fr,pdf.artifact(repeat([.],gap:1pt)))#h(4pt)#counter(page).at(target).first()])))
    }
    outline(title:none,target:sel,depth:dep)
  }
  sec([ABSTRACT])
  s("abstract")
  flip()
  if not blind and has(s("acknowledgements")){sec([ACKNOWLEDGEMENTS]);s("acknowledgements");flip()}
  if not blind and has(s("dedication")){sec([DEDICATION]);align(center,text12(s("dedication")));flip()}
  sec([TABLE OF CONTENTS])
  outline-items(heading.where(outlined:true),dep:if m("list-subheadings",d:true){6}else{1})
  flip()
  context {
    for (k,t,b) in ((table,[LIST OF TABLES],m("list-tables",d:false)),(image,[LIST OF FIGURES],m("list-figures",d:false))){
      let sel=figure.where(kind:k)
      if b and query(sel).any(x=>x.caption!=none and x.outlined){
        sec(t)
        outline-items(sel,dep:1)
        flip()
      }
    }
  }
  if has(s("symbols")){sec([LIST OF SYMBOLS AND ABBREVIATIONS]);s("symbols");flip()}
  if has(s("preface")){sec([PREFACE]);s("preface");flip()}
  let cap(e)=context {
    let marker=[#e.supplement #e.counter.display(e.numbering): #e.body]
    block(width:100%,above:0pt,below:0pt,sticky:true,align(left,text12(marker,w:"bold",leading:1.8pt)))
  }
  show figure.caption: cap
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1",gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1",gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image): q=>context {
    if q.placement==none {set block(above:pitch,below:pitch);q}
    else{set place(clearance:calc.max(pitch,place.clearance.to-absolute()));q}
  }
  show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set table(align:left+top,inset:(x:6pt,y:4pt),stroke:none)
  show table.cell:set par(first-line-indent:0pt,leading:2.3pt,spacing:2.3pt,justify:false)
  show table.cell:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table): q=>context {
    let vv=if q.body.func()==table {q.body}else if q.body.has("children"){q.body.children.find(c=>c.func()==table)}else{none}
    if vv==none {q}else{
      let tall=measure(vv,width:468pt).height + (if q.caption==none {0pt}else{48pt}) > 648pt
      let first=q.location()
      let token=("niu-table",first)
      let heading=vv.children.first(default:none)
      let has-head=heading!=none and heading.func()==table.header
      let width=measure(vv,width:468pt).width
      if tall {flip()}
      set table(inset:0pt,stroke: (_,y)=>(bottom:if y==0{.5pt}))
      show table.cell: cc=>context {
        let here-start=query(metadata).find(m=>m.value==token)
        let repeated=tall and has-head and cc.y==0 and here-start!=none and here().page()>here-start.location().page()
        let e=if repeated {24pt}else{0pt}
        set align(left+top)
        set par(first-line-indent:0pt,leading:2.3pt,spacing:2.3pt,justify:false)
        if cc.y==0 and cc.x==0{
          if repeated{
            let n=counter(figure.where(kind:table)).at(first).first()
            place(top+left,pdf.artifact(box(width:144pt,text12([Table #n (continued)],w:"bold",leading:1.8pt))))
          }
          place(top+left,dy:e,pdf.artifact(line(length:width,stroke:.75pt)))
        }
        if repeated {v(e)}
        pad(x:6pt,cc.body)
        if cc.y==0 {v(4pt)}
      }
      block(width:100%,above:if tall {0pt}else{gap},below:gap,breakable:tall,[#metadata(token)#q])
    }
  }
  let parts(it)=if it.has("children"){it.children}else{(it,)}
  let lev(x)=if x.func()==heading{let l=x.fields().at("level",default:auto);if l==auto{x.fields().at("depth",default:1)}else{l}}else{0}
  let flow(raw,appendix:false,letter:"")={
    let nodes=parts(raw)
    let i=0
    let c=0
    let counts=(0,0,0,0,0)
    while i < nodes.len(){
      let x=nodes.at(i)
      i+=1
      let l=lev(x)
      if l==1 and not appendix {
        c+=1
        counts=(0,0,0,0,0)
        if c>1{flip()}
        sec([CHAPTER #c: #upper(x.body)])
      }else if l==1{
        heading(level:2,numbering:none,x.body)
      }else if l>1{
        let z=calc.min(l - 2,4)
        for j in range(z+1,5){counts.at(j)=0}
        counts.at(z)+=1
        let tail=counts.slice(0,z+1).filter(j=>j>0)
        let pref=if m("number-headings",d:false) { if appendix{[#letter.#numbering("1.1",..tail) ]}else{[#numbering("1.1",calc.max(1,c),..tail) ]} }else{[]}
        if l>=5{
          while i < nodes.len() and nodes.at(i).func()==parbreak{i+=1}
          let j=i
          while j < nodes.len() and nodes.at(j).func() not in (parbreak,heading,figure,table,enum,list,math.equation){j+=1}
          let content=nodes.slice(i,j).join()
          let textpart=x.body
          let t=if textpart.fields().at("text",default:"").ends-with("."){pref+textpart}else{pref+textpart+[.]}
          if has(content){
            context {
              let ital=l>=6
              let w=measure(box(text12(t,w:"bold",italic:ital))).width
              if w < 394pt {
                block(width:100%,above:gap,below:gap,sticky:true,{
                  set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
                  place(top+left,dx:36pt,heading(level:l,numbering:none,t))
                  h(36pt+w+.33em)
                  content
                })
              }else{
                block(width:100%,sticky:true,inset:(left:36pt),heading(level:l,numbering:none,t))
                content
              }
            }
          }else{block(width:100%,sticky:true,inset:(left:36pt),heading(level:l,numbering:none,t))}
          i=j
        }else{
          heading(level:l,numbering:none,pref+x.body)
        }
      }else{x}
    }
  }
  flow(s("body"))
  if has(s("bibliography")){
    flip();sec(upper(m("reference-heading",d:"references")))
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:gap,hanging-indent:36pt)
  }
  if has(s("appendix")){
    let xs=parts(s("appendix"))
    let cuts=xs.enumerate().filter(((_,x))=>lev(x)==1).map(((k,_))=>k)
    let useful(d)=if d.has("children"){d.children.any(useful)}else if d.func() in (parbreak,metadata,heading,(context []).func()) or d==[] or d==[ ]{false}else if d.has("text"){d.text.match(regex("\\S"))!=none}else{true}
    if cuts.len()==0{
      if useful(s("appendix")){flip();sec([APPENDIX A]);flow(s("appendix"),appendix:true,letter:"A")}
    }else{
      let n=0
      for (j,k) in cuts.enumerate(){
        let prefix=if j==0{xs.slice(0,k)}else{()}
        let anchor=if k>0 and repr(xs.at(k - 1).func())=="context"{xs.at(k - 1)}else{[]}
        if prefix.len()>0 and repr(prefix.last().func())=="context"{let ignored=prefix.pop()}
        let end=cuts.at(j + 1,default:xs.len())
        if end < xs.len() and repr(xs.at(end - 1).func())=="context"{end-=1}
        let data=(prefix+xs.slice(k + 1,end)).join()
        if useful(data){
          n+=1;flip();anchor
          let mark=numbering("A",n);let v=xs.at(k).body
          sec(if has(v){[APPENDIX #mark: #upper(v)]}else{[APPENDIX #mark]})
          flow(data,appendix:true,letter:mark)
        }
      }
    }
  }
}
