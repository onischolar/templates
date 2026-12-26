#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let kind=if doc{"Dissertation"}else{"Thesis"}
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let sz=int(get("font_size",d:"12"))*1pt
  let lead=1.3*sz
  let single=.15*sz
  let font=if get("font_family",d:"times")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let copyright=get("copyright",d:"yes")=="yes" and has(name) and has(get("graduation"))
  let numbered-by-chapter=get("figure_numbering",d:"sequence")=="chapter"
  let title=upper(if has(get("title_breaks")){get("title_breaks")}else{meta.title})
  let committee=get("committee").split("\n").filter(x=>x!="")
  let year=get("graduation").split(" ").last()
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let ac=app.filter(is-top).len()
  let by-chapter=n=>{let ch=counter(heading).get().first();if ch>0{[#ch.#n]}else{[#n]}}
  let head(fmt)=context align(right,counter(page).display(fmt))
  let trim-caption(c)={
    let out=[]
    for node in seq(c){
      if node.has("text"){
        let s=node.text
        let parts=s.split(".")
        out+=text(parts.first())
        if parts.len()>1{break}
      }else{out+=node}
    }
    out
  }
  let titlepart(singleline:false)={
    set par(first-line-indent:0pt,leading:if singleline{single}else{lead},spacing:lead)
    context {
      let lines=title.split("\n")
      if lines.len()==1{
        let words=title.split(" ")
        let current=""
        let rows=()
        let limit=6.5in
        for word in words{
          let trial=if current==""{word}else{current+" "+word}
          if measure(text(trial)).width<=limit or current==""{
            current=trial
          }else{
            rows.push(current)
            limit=measure(text(current)).width
            current=word
          }
        }
        if current!=""{rows.push(current)}
        lines=rows
      }
      for (i,ln) in lines.enumerate(){if i>0{linebreak()};ln}
    }
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:font,size:sz,lang:"en",hyphenate:false,top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let author-statement=align(center,[
    A #kind
    #linebreak()
    by
    #if has(name){linebreak();upper(name)}
  ])
  align(center,grid(rows:(1fr,auto,1fr),columns:100%,align:(x,y)=>if y==0{center+top}else if y==1{center+horizon}else{center+bottom},
    titlepart(),
    author-statement,
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      [Submitted to the Graduate School]
      linebreak()
      [of East Texas A&M University]
      linebreak()
      [in partial fulfillment of the requirements]
      linebreak()
      [for the degree of]
      if has(get("degree_name")){linebreak();upper(get("degree_name"))}
      if has(get("graduation")){linebreak();get("graduation")}
    }
  ))
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    grid(rows:(1fr,auto,1fr),columns:100%,align:(x,y)=>if y==0{center+top}else if y==1{center+horizon}else{left+bottom},
      titlepart(),
      author-statement,
      {
        [Approved by:]
        if has(get("advisor")){parbreak();[Advisor: #get("advisor")]}
        if committee.len()>0{
          parbreak()
          grid(columns:(1in,1fr),align:left+top,[Committee:],{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            for (i,m) in committee.enumerate(){if i>0{linebreak()};m}
          })
        }
        for (key,label) in (("department_head","Head of Department"),("college_dean","Dean of the College"),("graduate_dean","Dean of the Graduate School")){
          if has(get(key)){parbreak();[#label: #get(key)]}
        }
      }
    )
    pagebreak(weak:true)
    set page(numbering:"i",header:head("i"),header-ascent:27pt,footer:none)
    counter(page).update(3)
    if copyright{
      align(center+horizon,[
        Copyright © #year
        #linebreak()
        #name
      ])
      pagebreak(weak:true)
    }
    let major(n,c,outlined:true,newpage:true)={
      if newpage{pagebreak(weak:true)}
      {
        show heading:set text(size:sz,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let prelim=get("toc_prelim",d:"no")=="yes"
    if has(at("abstract")){
      pagebreak(weak:true)
      v(1.5in)
      major([ABSTRACT],{
        align(center,{
          titlepart(singleline:true)
          if has(name){parbreak();[#name#if has(get("degree_abbreviation")){[, #get("degree_abbreviation")]}]}
          linebreak()
          [East Texas A&M University#if has(year){[, #year]}]
        })
        if has(get("advisor")){parbreak();{set par(first-line-indent:0pt);align(left,[Advisor: #get("advisor") #get("advisor_degree")])}}
        v(sz+lead)
        at("abstract")
        if has(get("keywords",d:())){parbreak();emph[Keywords: ]+get("keywords")}
      },outlined:prelim,newpage:false)
    }
    if has(at("acknowledgements")) and not meta.is_blind{major([ACKNOWLEDGMENTS],at("acknowledgements"),outlined:prelim)}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      context {
        let body-heads=query(heading.where(level:1,outlined:true)).filter(h=>h.numbering!=none and h.supplement==[Chapter])
        show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,{
          if body-heads.len()>0 and e.element.location()==body-heads.first().location(){[CHAPTER];parbreak()}
          link(e.element.location(),e.indented(
            if e.element.supplement==[Chapter] and e.level==1 and e.element.numbering!=none{[#counter(heading).at(e.element.location()).first(). ]}
            else if e.element.supplement==[Appendix] and e.level==1{if ac>1{[#numbering("A.",counter(heading).at(e.element.location()).first()) ]}else{[APPENDIX: ]}}
            else{[]},
            [#if e.level==1 and e.element.supplement!=[Appendix]{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
          ))
        })
        outline(title:none,depth:int(get("toc_depth",d:"6")),indent:.5in)
      }
    },outlined:false)
    for (k,n,label) in ((table,[LIST OF TABLES],[TABLE]),(image,[LIST OF FIGURES],[FIGURE])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>1{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            align(left,label)
            show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
              {
                let loc=e.element.location()
                let ch=query(selector(heading.where(level:1,supplement:[Chapter])).before(loc)).last(default:none)
                let n=e.element.counter.at(loc).first()
                if numbered-by-chapter and ch!=none{[#counter(heading).at(ch.location()).first().#n.]}else{[#n.]}
              },
              [#trim-caption(e.body()) #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          })
        }
      }
    }
    pagebreak(weak:true)
    set page(numbering:"1",header:context {
      let start=query(<etamu-body-start>).first(default:none)
      if start!=none{align(right,str(here().page()-start.location().page()+1))}
    },header-ascent:27pt)
    counter(page).update(1)
    [#metadata(none) <etamu-body-start>]
    show:oni-academic-defaults.with(table-align:left,continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display(if numbered-by-chapter{by-chapter}else{"1"}) (continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:none)
    show heading:set text(size:sz,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:"1")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      CHAPTER #context counter(heading).display("1")
      #linebreak()
      #upper(it.body)
    ]))
    show heading.where(level:2):it=>block(width:100%,above:lead,below:lead,sticky:true,align(center,strong(it.body)))
    show heading.where(level:3):set text(weight:"bold")
    show heading.where(level:4):set text(weight:"bold",style:"italic")
    show heading.where(level:5):set text(style:"italic")
    set figure(numbering:if numbered-by-chapter{by-chapter}else{"1"},gap:6pt)
    show figure:set block(above:sz*2,below:sz*2)
    show figure:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:if get("figure_caption",d:"top")=="top"{top}else{bottom})
    show figure.caption:it=>block(width:100%,below:4pt,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(left,{
        if it.kind==table or get("figure_caption",d:"top")=="top"{
          strong[#it.supplement #context it.counter.display(it.numbering)]
          linebreak()
          emph(it.body)
        }else{
          [#it.supplement #context it.counter.display(it.numbering). #it.body]
        }
      })
    })
    set math.equation(numbering:if numbered-by-chapter{n=>[(#by-chapter(n))]}else{"(1)"})
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show table.header:set text(weight:"regular")
    show footnote.entry:set text(size:sz)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){
        if is-top(node){
          pagebreak(weak:true)
          if numbered-by-chapter{
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
          }
        }
        node
      }
    }
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      if ac>1{
        {
          show heading.where(level:1):set heading(numbering:none)
          show heading.where(level:1):it=>align(center+horizon,it.body)
          heading(level:1,numbering:none,[APPENDICES])
        }
      }
      set heading(numbering:none,supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:if ac>1{"A"}else{none})
      show heading.where(level:1):it=>align(center+horizon,[
        #if ac>1{[APPENDIX #context counter(heading).display("A")]}else{[APPENDIX]}
        #linebreak()
        #upper(it.body)
      ])
      set figure(numbering:n=>{let ch=counter(heading).get().first();if ac>1 and ch>0{[#numbering("A",ch)-#n]}else{[#n]}},outlined:false)
      set math.equation(numbering:n=>{let ch=counter(heading).get().first();if ac>1 and ch>0{[(#numbering("A",ch)-#n)]}else{[(#n)]}})
      show:oni-academic-defaults.with(table-align:left,continued:(p,last)=>if p==0{none}else{
        context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display(n=>{let ch=counter(heading).get().first();if ac>1 and ch>0{[#numbering("A",ch)-#n]}else{[#n]}}) (continued)]))
      })
      if not app.any(is-top){heading(level:1,[Supplementary Material]);pagebreak(weak:true)}
      for node in app{
        if is-top(node){
          pagebreak(weak:true)
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          node
          pagebreak(weak:true)
        }else{node}
      }
    }
    if has(at("vita")) and not meta.is_blind{
      major([VITA],{
        at("vita")
        if has(get("vita_address")){parbreak();[Send correspondence to:];parbreak();get("vita_address")}
      })
    }
  }
}
