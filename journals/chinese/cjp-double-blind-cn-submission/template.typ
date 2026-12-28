#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let plain(c,fs:10.5pt,pitch:23.4pt,font:cn,weight:"regular",style:"normal",edge:left,hang:0pt)=if c not in ([],none,""){
    block(width:100%,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:hang,leading:pitch - fs,spacing:pitch - fs,justify:edge==left)
      align(edge,c)
    })
  }
  let note(tag,k,en:false,private:false)=if m(k)!="" and (not private or not blind){
    plain([#strong(tag)#m(k)],font:if en{latin-serif}else{cn})
  }
  let registry=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(v=>v not in ("",none)).dedup()
  let us=authors.map(units).flatten().dedup()
  let bylines(en:false)={
    let nn=if en{"name_en"}else{"name"}
    let all=authors.filter(a=>a.at(nn,default:"")!="").map(a=>{
      let ix=if us.len()>1{units(a).dedup().map(u=>str(us.position(x=>x==u)+1))}else{()}
      [#a.at(nn)#if ix.len()>0{super(ix.join(","))}]
    })
    if all.len()>0{plain(all.join(if en{", "}else{"，"}),font:if en{latin-serif}else{cn},style:if en{"italic"}else{"normal"})}
    for (i,u) in us.enumerate(){
      let provided=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
      let txt=if not en{u}else if provided!=none{provided.name_en}else{""}
      if txt not in ("",none){plain([#if us.len()>1{[#(i+1). ]}#txt],font:if en{latin-serif}else{cn},style:if en{"italic"}else{"normal"})}
    }
    note(if en{[Corresponding author: ]}else{[通信作者：]},if en{"correspondence_en"}else{"correspondence"},en:en,private:true)
  }
  let abstract(en:false)={
    let en-labels=("Objective","Methods","Results","Conclusions")
    let cn-labels=("目的","方法","结果","结论")
    let name=("objective","methods","results","conclusions")
    let a=name.zip(if en{en-labels}else{cn-labels}).map(((k,label))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if c!=[]{[#strong(if en{[#label]}else{[\[#label\]]})#h(.55em)#c]}
    }).filter(x=>x!=none)
    let data=if a.len()>0{a.join([　])}else{s(if en{"abstract-en"}else{"abstract"})}
    if data!=[]{
      show figure.where(kind: image): _ => if en{[ (Figure omitted from abstract; move to the main text.) ]}else{[（摘要中的图未排入，请移至正文。）]}
      show figure.where(kind: table): _ => if en{[ (Table omitted from abstract; move to the main text.) ]}else{[（摘要中的表未排入，请移至正文。）]}
      show table: _ => if en{[ (Table omitted from abstract; move to the main text.) ]}else{[（摘要中的表未排入，请移至正文。）]}
      show image: _ => if en{[ (Image omitted from abstract; move to the main text.) ]}else{[（摘要中的图片未排入，请移至正文。）]}
      plain([#strong(if en{[【Abstract】]}else{[【摘要】]}) #data],font:if en{latin-serif+zh-serif}else{cn})
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:20mm),header:none,footer:none)
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:12.9pt,spacing:12.9pt,first-line-indent:(amount:21pt,all:true),justify:true)
  let only=m("authors_only")=="yes" and not blind
  let author-page={
  if not blind and (authors.len()>0 or m("correspondence")!="" or m("correspondence_en")!=""){
    plain(meta.title,fs:16pt,pitch:31.2pt,weight:"bold")
    bylines()
    if m("title_en")!=""{v(6pt);plain(m("title_en"),fs:16pt,pitch:31.2pt,font:latin-serif,weight:"bold")}
    bylines(en:true)
    note([基金项目：],"funding")
    note([Fund program: ],"funding_en",en:true)
    note([临床试验注册：],"registration")
    note([Trial registration: ],"registration_en",en:true)
    note([伦理审批：],"ethics")
    note([利益冲突　],"conflict")
    note([作者贡献声明　],"contributions")
    if s("acknowledgements")!=[]{plain([#strong[志谢　]#s("acknowledgements")])}
    if not only{pagebreak()}
  }else if only{
    plain(meta.title,fs:16pt,pitch:31.2pt,weight:"bold")
  }
  }
  if only{return author-page}
  author-page
  plain(meta.title,fs:16pt,pitch:31.2pt,weight:"bold")
  abstract()
  note([基金项目：],"funding_blind")
  note([临床试验注册：],"registration_blind")
  if meta.keywords_list.len()>0{plain([#strong[关键词：]#meta.keywords_list.join("；")])}
  if m("title_en")!=""{v(8pt);plain(m("title_en"),fs:16pt,pitch:31.2pt,font:latin-serif,weight:"bold")}
  abstract(en:true)
  note([Fund program: ],"funding_en_blind",en:true)
  note([Trial registration: ],"registration_en_blind",en:true)
  if meta.keywords_en_list.len()>0{plain([#strong[【Key words】] #meta.keywords_en_list.join("；")],font:latin-serif+zh-serif)}
  if s("abstract")!=[] or s("abstract-en")!=[]{v(10.5pt)}
  let body=slots.body
  let f=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=f!=none and f.body in ([前言],[绪论],[引言],[Introduction])
  set heading(numbering:(..c)=>{
    let d=c.pos()
    if d.len()==1{[]}
    else if d.len()==2{numbering("1.",d.last())}
    else if d.len()==3{numbering("（1）",d.last())}
    else{numbering("①",d.last())}
  })
  show heading:t=>context{
    let num=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    if not (intro and t.depth==1 and t.body==f.body){
      block(sticky:true,above:if t.depth==1{8pt}else{4.5pt},below:3pt,
        plain([#if num!=[]{[#num#h(.7em)]}#t.body],fs:if t.depth==1{12pt}else{10.5pt},
          weight:"bold",edge:if t.depth==1{center}else{left}))
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9pt,font:cn)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show regex("[!-~]{48,}"):t=>t.text.clusters().chunks(13).map(c=>c.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let moved=<cjim-consolidated-panel>
  let tail-id(ident)=label("cjim-tail-"+repr(ident).slice(1,-1))
  show ref:t=>context{
    let ps=query(moved)
    let mt=ps.find(x=>x.value.at("label",default:none)==t.target)
    if mt==none{t}else{
      let same=ps.filter(x=>x.value.kind==mt.value.kind)
      let n=same.position(x=>x.value.at("label",default:none)==t.target)+1
      let to=query(tail-id(t.target)).at(0,default:none)
      let v=[#(if mt.value.kind==table{[表]}else{[图]}) #n]
      if to==none{v}else{link(to.location(),v)}
    }
  }
  {
    show figure:f=>if f.kind in (image,table){[#metadata(f)#moved]}else{f}
    note([伦理审批：],"ethics_blind")
    body
    if s("appendix")!=[]{heading(numbering:none)[附录];s("appendix")}
  }
  note([利益冲突　],"conflict_blind")
  note([作者贡献声明　],"contributions_blind")
  if slots.bibliography not in (none,[]){
    block(sticky:true,plain([参考文献],fs:12pt,weight:"bold",edge:center))
    render-bib(slots.bibliography,size:9pt,leading:14.4pt,entry-spacing:14.4pt)
  }
  let rows(k,n)=m(k).split("\n").map(v=>v.split("｜")).filter(x=>x.len()==2 and x.first()==str(n))
  set figure(gap:5pt)
  show figure.caption:set align(left)
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set table(stroke:none,inset:(x:2.4pt,y:3pt),align:center)
  show table:set text(size:9pt,font:cn)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  counter(figure.where(kind:image)).update(0)
  counter(figure.where(kind:table)).update(0)
  context{
    let panels=query(moved)
    if panels.len()>0{pagebreak(weak:true)}
    let ix=0;let tx=0
    for e in panels{
      let fig=e.value
      let tab=fig.kind==table
      if tab{tx+=1}else{ix+=1}
      let n=if tab{tx}else{ix}
      let l=fig.at("label",default:none)
      let mark=if l==none{[]}else{[#metadata(none)#tail-id(l)]}
      let body=fig.body
      if tab{
        show table:t=>{
          let head=t.children.at(0,default:none)
          let cells=t.children
          let indexes=rows("table_rules",n).map(x=>x.last())
          if head!=none and head.func()==table.header and not cells.any(v=>v.func()==table.hline){
            let count=head.children.len()
            let middle=()
            for (j,c) in cells.slice(1).enumerate(){
              if calc.rem(j,count)==0 and str(calc.floor(j/count)+1) in indexes{middle.push(table.hline(stroke:.45pt))}
              middle.push(c)
            }
            table(columns:t.columns,align:t.align,
              table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),..middle,table.hline(stroke:.8pt))
          }else{t}
        }
        figure([#mark#body],kind:table,caption:if fig.caption==none{none}else{fig.caption.body},supplement:[表],placement:none)
      }else{
        let extra=rows("figure_notes",n)
        show grid:g=>block(sticky:true,breakable:false,g)
        show figure.where(kind:image):set block(breakable:true)
        show figure.caption.where(position:bottom):c=>context block(width:100%,breakable:true,{
          c
          for x in extra{plain(x.last(),fs:9pt,pitch:14.4pt)}
        })
        figure([#mark#body],kind:image,caption:if fig.caption==none{none}else{fig.caption.body},
          supplement:[图],placement:none)
        if fig.caption==none{for x in extra{plain(x.last(),fs:9pt,pitch:14.4pt)}}
      }
      if tab{for x in rows("table_notes",n){plain(x.last(),fs:9pt,pitch:14.4pt)}}
    }
  }
}
