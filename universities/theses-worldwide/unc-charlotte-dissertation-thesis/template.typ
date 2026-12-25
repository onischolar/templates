#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")={let x=meta.at(k,default:d);if x==none or x=="" {d} else {x}}
  let s(k)=slots.at(k,default:[])
  let blind=g("is_blind",d:false)
  let names=if blind {()} else {g("authors",d:()).map(x=>x.name)}
  let person=names.join(", ")
  let title=g("title")
  let phd=g("degree_type",d:"doctoral")=="doctoral"
  let kind=if phd {"dissertation"} else {"thesis"}
  let degree=g("degree_name",d:if phd {"Doctor of Philosophy"} else {"Master of Science"})
  let chair=if blind {""} else {g("committee_chair")}
  let members=if blind {()} else {(chair,)+g("committee").split("\n").filter(x=>x!="" and x!=chair)}
  let members=members.filter(x=>x!="")
  let bound=g("binding",d:"standard")=="bound"
  let left-margin=if bound {108pt} else {72pt}
  let content-width=540pt - left-margin
  let folio-style=state("uncc-folio","i")
  let chapter=state("uncc-section","1")
  let appendix=counter("uncc-appendix")
  let next()=pagebreak(weak:true)
  let single(c)={set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt);c}
  let head(c,listed:true,gap:30.2pt)=block(width:100%,above:0pt,below:gap,sticky:true,align(center,heading(c,level:1,numbering:none,outlined:listed)))
  let part(c,b,listed:true,gap:30.2pt)={next();head(c,listed:listed,gap:gap);b}
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
  }
  let figure-number(f,loc)=[#chapter.at(loc).#f.caption.counter.at(loc).first()]
  let folio= context align(right,numbering(folio-style.get(),counter(page).get().first()))
  set document(title:title,author:names)
  set page(paper:"us-letter",margin:(left:left-margin,right:72pt,top:72pt,bottom:72pt),header:none,footer:none)
  set text(font:latin-serif+zh-serif,lang:"en",region:"US",size:12pt,fill:black,top-edge:11.2pt,bottom-edge:0pt)
  set par(leading:16.4pt,spacing:16.4pt,first-line-indent:(amount:36pt,all:true),justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"regular")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:16.4pt,below:16.4pt,sticky:true)
  show link: set text(fill:black)
  show footnote.entry: it=>single(it)
  show quote.where(block:true): it=>block(inset:(left:36pt),single(it.body))
  set table(align:left+top)
  show table.cell: set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt,justify:false)
  set figure(gap:10pt,numbering:n=>[#chapter.get().#n])
  set figure.caption(separator:[. ])
  show figure.caption: it=>block(width:100%,above:0pt,below:0pt,align(left,single(it)))
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption.where(position:top): it=>block(width:100%,above:0pt,below:0pt,sticky:true,align(left,single(it)))
  show figure.where(kind:table): f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    let required=measure(f.body,width:content-width).height+(if f.caption==none {0pt}else{measure(single(f.caption.body),width:content-width).height+10pt})
    set block(breakable:required>648pt)
    if f.caption==none or hd==none or hd.func()!=table.header {f}
    else {
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let w=if equal {content-width} else {measure(t,width:content-width).width}
      let header-columns=if equal {range(n).map(_=>1fr)} else {t.columns}
      // Measure the tallest header content with the same column widths and cell insets.
      let header-cells=hd.children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
        let c=x.fields()
        let b=if x.func()==table.cell {c.at("body",default:[])} else {x}
        grid.cell(colspan:c.at("colspan",default:1),single(b))
      })
      let header-height=measure(grid(columns:header-columns,inset:(x:0.7em,y:0pt),..header-cells),width:w).height
      set table(stroke:none)
      show table.cell: cell=>context{
        let head=cell.y==0
        let continuation=head and here().page()>f.location().page()
        let words=if continuation {
          block(width:w,above:0pt,below:0pt,single([Table #figure-number(f,f.location()) #f.caption.body (continued)]))
        } else {[]}
        let sep=if continuation {measure(words,width:w).height+10pt} else {0pt}
        block(width:if equal {w*cell.colspan/n} else {auto},above:0pt,below:0pt,{
          if head and cell.x==0 {
            if continuation {place(top+left,pdf.artifact(words))}
            place(top+left,dy:sep,line(length:w,stroke:0.9pt))
            place(top+left,dy:sep+header-height+8.4pt,line(length:w,stroke:0.5pt))
          }
          if continuation {v(sep,weak:false)}
          single(cell)
        })
      }
      f
    }
  }
  show figure.where(kind:image): it=>context {
    if it.placement==none {block(above:16.4pt,below:16.4pt,it)} else {it}
  }

  let crow(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
  let blank=box(height:11.2pt)
  let cover-top={
    crow(upper(title))
    v(44pt)
    crow([by])
    v(16.4pt)
    crow(if person not in (none, "") {person} else {blank})
    v(57.8pt)
    crow([A #kind submitted to the faculty of\
      The University of North Carolina at Charlotte\
      in partial fulfillment of the requirements\
      for the degree of #degree in\
      #if g("major")!="" {g("major")} else {blank}])
    v(16.4pt)
    crow([Charlotte])
    v(16.4pt)
    crow(if g("year")!="" {g("year")} else {blank})
  }
  cover-top
  if members.len()>0 {
    context{
      let used=measure(block(width:content-width,above:0pt,below:0pt,cover-top)).height
      let approval-width=calc.min(180pt,content-width - 252pt)
      let heights=members.map(n=>measure(block(width:approval-width,above:0pt,below:0pt,single(n))).height)
      let extra=heights.map(x=>calc.max(0pt,x - 11.2pt)).sum()
      let latest=645pt - 11.2pt - extra - 30.6pt * members.len()
      let approved-start=calc.max(used+13.8pt,calc.min(427.8pt,latest))
      let step=calc.max(27.6pt,calc.min(55.2pt,(645pt - approved-start - 11.2pt - extra)/members.len()))
      if approved-start+step*members.len()+11.2pt+extra>648pt {
        v(13.8pt)
        pad(left:252pt,{
          single([Approved by:])
          for n in members {v(12pt);line(length:approval-width,stroke:.5pt);single(n)}
        })
      } else {
        v(approved-start - used)
        pad(left:252pt,block(width:approval-width,height:step*members.len()+11.2pt+extra,above:0pt,below:0pt,breakable:false,{
          place(top+left,dy:0pt,single([Approved by:]))
          let dy=step
          for (i,n) in members.enumerate() {
            place(top+left,dy:dy - 2.6pt,line(length:approval-width,stroke:.5pt))
            place(top+left,dy:dy,block(width:approval-width,above:0pt,below:0pt,single(n)))
            dy+=step+calc.max(0pt,heights.at(i) - 11.2pt)
          }
        }))
      }
    }
  }

  next()
  set page(numbering:"i",header:folio,header-ascent:8.5pt)
  counter(page).update(2)
  if g("copyright_page",d:true) {
    v(1fr)
    crow([©#g("year")\ #if person not in (none, "") {person} else {blank}\ ALL RIGHTS RESERVED])
    v(43.4pt)
    next()
  }
  head([ABSTRACT],listed:false,gap:30.2pt)
  crow({
    if blind or person in (none, "") {title} else {[#upper(person). #title]}
    if chair!="" {linebreak();[(Under the direction of #upper(chair))]}
  })
  v(30.2pt)
  s("abstract")

  if not blind and s("acknowledgements")!=[] {part([ACKNOWLEDGEMENTS],s("acknowledgements"),listed:false)}
  if not blind and s("dedication")!=[] {part([DEDICATION],s("dedication"),listed:false)}
  let lists(target,k:none)={
    let indent(l)=if k==none {(0pt,35.3pt,56.9pt,78.5pt).at(l,default:78.5pt)} else {0pt}
    set par(first-line-indent:0pt,leading:16.4pt,spacing:16.4pt)
    show outline.entry: e=>{
      let loc=e.element.location()
      let name=if k==none {if e.level==1 {upper(e.body())} else {e.body()}} else {[#k #figure-number(e.element,loc). #e.body()]}
      let pre=if k==none {e.prefix()} else {[]}
      let label=if pre==[] {name} else {[#pre #name]}
      block(width:100%,above:16.4pt,below:16.4pt,breakable:false,
        link(loc,pad(left:indent(e.level - 1),
          grid(columns:(1fr,28pt),column-gutter:12pt,align:(left+top,right+bottom),
            single(label),single(e.page())))))
    }
    outline(title:none,target:target,depth:if k==none {4} else {none},indent:indent)
  }

  part([TABLE OF CONTENTS],lists(heading),listed:false)
  context{
    for (k,l,h) in ((table,"Table",[LIST OF TABLES]),(image,"Figure",[LIST OF FIGURES])) {
      let tgt=figure.where(kind:k)
      if query(tgt).any(x=>x.outlined) {part(h,lists(tgt,k:l),gap:16.4pt)}
    }
  }
  let abbr=g("abbreviation_rows").split("\n").map(r=>r.split(regex(" *\| *"))).filter(r=>r.len()>=2)
  if abbr.len()>0 or s("abbreviations")!=[] {
    part([LIST OF ABBREVIATIONS],{
      if abbr.len()>0 {
        set table(stroke:none,inset:(_,y)=>(left:0pt,right:3pt,top:if y==0 {0pt} else {2pt},bottom:2pt))
        table(columns:(108pt,1fr),align:left+top,
          table.header([Abbreviation],[Definition]),
          ..abbr.map(r=>(r.first(),r.slice(1).join(" | "))).flatten())
      }
      single(s("abbreviations"))
    },gap:16.4pt)
  }
  if s("preface")!=[] {part([PREFACE],s("preface"),gap:16.4pt)}
  next()
  set page(numbering:"1")
  folio-style.update("1")
  counter(page).update(1)
  counter(heading).update(0)
  {
    set heading(numbering:(..a)=>{
      let z=a.pos()
      if z.len()==1 {[CHAPTER #z.first():]} else {numbering("1.1",..z)}
    })
    show heading.where(level:1): h=>{
      next()
      context{
        chapter.update(str(counter(heading).at(h.location()).first()))
        reset()
      }
      block(width:100%,above:0pt,below:30.2pt,sticky:true,align(center,upper(h)))
    }
    s("body")
  }
  if s("bibliography")!=none and s("bibliography")!=[] {
    part([REFERENCES],{
      show link: it=>it.body
      render-bib(s("bibliography"),size:12pt,leading:2.6pt,entry-spacing:16.4pt,hanging-indent:36pt)
    })
  }
  for k in ("appendix","appendix-b","appendix-c") {
    if s(k)!=[] {
      next()
      appendix.step()
      context{
        let letter=numbering("A",appendix.get().first())
        chapter.update(letter)
        reset()
        let label=g(k.replace("-","_")+"_title")
        head([APPENDIX #letter#if label!="" [: #upper(label)]])
        show figure: set figure(outlined:false)
        s(k)
      }
    }
  }
}
