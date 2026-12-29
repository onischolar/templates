#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let authors=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let title=m("title")
  let cn=zh-serif+latin-serif
  let tx(x,z:12pt,f:cn,b:false)=text([#x],font:f,size:z,weight:if b{"bold"}else{"regular"},top-edge:z,bottom-edge:0pt)
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  let br()=pagebreak(weak:true)
  let term=<cczu-term>
  let cz=<cczu-abstract>
  let ez=<cczu-abstract-en>
  let iz=<cczu-toc>
  let fr=<cczu-front>
  let start=<cczu-main>
  let stop=<cczu-last>
  let tocmark=<cczu-toc-row>
  let name=[常州大学创新实践成果替代本科毕业论文（设计）报告]
  let decl=[常州大学创新实践成果替代]
  let decl2=[本科毕业论文（设计）报告独创性声明]
  let dt(x,after)=block(width:100%,above:0pt,below:after,sticky:true,mid(tx(x,z:18pt,f:zh-strong)))
  let pen(w)=box(width:w,stroke:(bottom:.55pt))
  let dline=[日期：#pen(20pt)年#pen(17pt)月#pen(17pt)日]
  let base=6pt
  let folio(xs)=place(bottom,dy:-14mm,block(width:100%,mid(tx(xs))))
  let get(k)=query(k).first().location().page()
  let pg(p)=if p>=get(start){str(p - get(start) + 1)}else{numbering("I",p - get(fr) + 1)}
  let hnum(..n)={
    let a=n.pos()
    if a.len()==1{numbering("一、",a.first())}
    else if a.len() < 4{a.map(str).join(".")}
    else if a.len()==4{numbering("a.",a.last())}
    else{a.map(str).join(".")}
  }
  let num(e)=if e.numbering!=none{[#numbering(hnum,..counter(heading).at(e.location()))#h(1em)]}
  let sect(x,z:14pt,above:0pt,below:18pt)=block(width:100%,above:above,below:below,sticky:true,mid(tx(x,z:z,b:true)))
  let head(x,z:14pt,above:0pt,below:18pt)={
    show heading:e=>[#metadata(e.location())<cczu-toc-row>#sect(x,z:z,above:above,below:below)]
    heading(x,numbering:none)
  }
  set document(title:title,author:authors)
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:28mm,bottom:25mm),header:none,footer:none)
  set text(font:cn,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:base,spacing:base,first-line-indent:(amount:24pt,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      #align(right,flat(tx([学号：#m("student_id")],z:10.5pt,b:true)))
      #v(68pt)
      #mid(tx([常 州 大 学],z:42pt,b:true))
      #v(40pt)
      #mid(tx([创新实践成果替代本科毕 \ 业论文（设计）报告],z:36pt,b:true))
      #v(18pt)
      #mid(tx([（#m("cohort")届）],z:16pt,b:true))
      #v(1fr)
      #let field(x)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.7pt),mid(tx(x,z:14pt,b:true)))
      #let lab(x)=tx(x,z:14pt,b:true)
      #grid(columns:(86pt,1fr,86pt,1fr),column-gutter:5pt,row-gutter:22.5pt,align:(left+bottom,center+bottom,left+bottom,center+bottom),
        lab([题　　目]),grid.cell(colspan:3,field(title)),
        lab([成果类型]),grid.cell(colspan:3,field(m("achievement"))),
        lab([学　　生]),grid.cell(colspan:3,field(authors.join("、"))),
        lab([学　　院]),field(m("college")),lab([专业班级]),field(m("major_class")),
        lab([校内指导教师]),field(m("advisor")),lab([专业技术职务]),field(m("advisor_rank")),
        lab([校外指导老师]),field(m("external_advisor")),lab([专业技术职务]),field(m("external_rank")))
      #v(51pt)
      #mid(tx(m("completion_date"),z:14pt,b:true))
      #v(46pt)
    ]
    page[
      #dt(decl,17pt)
      #dt(decl2,40pt)
      本人声明所呈交的创新成果替代本科毕业论文（设计）报告是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得常州大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。
      #v(55pt)
      #align(center,flat([论文作者签名：　　　　　　　　　日期：　　　年　　月　　日]))
      #v(1fr)
      #dt(decl,17pt)
      #dt(decl2,27pt)
      常州大学有权保留本人所送交报告的复印件和电子文档，可以采用影印、缩印或其他复制手段保存论文。本人电子文档的内容和纸质论文的内容相一致。除在保密期内的保密论文外，允许论文被查阅和借阅，可以公布（包括刊登）论文的全部或部分内容。论文的公布（包括刊登）授权常州大学办理。
      #v(30pt)
      #align(center,flat([论文作者签名：#pen(104pt)#h(14pt)导师签名：#pen(104pt)]))
      #v(36pt)
      #align(center,flat([#dline#h(27pt)#dline]))
      #v(48pt)
    ]
  }
  [#metadata(none)<cczu-front>]
  if has(s("abstract")){
    [#metadata(none)<cczu-abstract>]
    sect([常州大学创新成果替代本科毕业论文（设计）报告],z:16pt,below:6pt)
    sect(title,z:16pt,below:24pt)
    flat(tx([摘　要：],b:true))
    s("abstract")
    if has(m("keywords")){parbreak();v(18pt);flat([#tx([关键词：],b:true)#m("keywords")])}
    br()
  }
  if has(s("abstract-en")){
    [#metadata(none)<cczu-abstract-en>]
    [#set text(font:latin-serif,lang:"en")
      #block(width:100%,sticky:true,below:24pt,mid(tx(if m("title_en")!="" {m("title_en")}else{title},z:16pt,f:latin-serif,b:true)))
      #tx([Abstract: ],f:latin-serif,b:true)#s("abstract-en")
      #if has(m("keywords_en")){parbreak();v(18pt);flat([#tx([Key words: ],f:latin-serif,b:true)#m("keywords_en")])}
    ]
    br()
  }
  context if (query(heading).any(h=>h.outlined and h.level<=2) or ("abstract","abstract-en","symbols","bibliography","appendix","acknowledgements","declaration").any(k=>has(s(k)))){
    [#metadata(none)<cczu-toc>]
    sect([目　录],z:16pt,below:70pt)
    {
      let line(l,d,indent:0pt)=block(width:100%,above:0pt,below:base,flat(link(d,[
        #h(indent)#l#box(width:1fr,repeat([.],gap:1pt))#h(4pt)#pg(d.page())
      ])))
      context{
        for (key,l) in ((cz,[摘要]),(ez,[Abstract]),(iz,[目录]),(term,[术语表])){
          let a=query(key).at(0,default:none)
          if a!=none{line(l,a.location())}
        }
      }
      show outline.entry:r=>context{
        let e=r.element
        let a=query(tocmark).find(x=>x.value==e.location())
        if a!=none{
          block(width:100%,above:0pt,below:base,flat(link(a.location(),[
            #h((e.level - 1)*12pt)#num(e)#e.body
            #box(width:1fr,repeat([.],gap:1pt))#h(4pt)#pg(a.location().page())
          ])))
        }
      }
      outline(title:none,depth:2)
      context{for x in query(<cczu-app-toc>){line(x.value,x.location())}}
    }
    br()
  }
  if has(s("symbols")){
    set page(footer:context folio(pg(here().page())),footer-descent:0pt)
    [#metadata(none)<cczu-term>]
    sect([术 语 表],z:16pt);s("symbols");br()
  }
  set page(header:place(top,dy:15.5mm,block(width:100%,stroke:(bottom:.75pt),
    inset:(bottom:1pt),mid(tx(name)))),footer:context{
    let p=here().page();let q=get(start); let end=get(stop)
    folio([第#(p - q + 1)页，共#(end - q + 1)页])
  },footer-descent:0pt)
  [#metadata(none)<cczu-main>]
  v(6pt)
  set heading(numbering:hnum)
  show heading:e=>context{
    [#metadata(e.location())<cczu-toc-row>]
    block(width:100%,above:9pt,below:9pt,sticky:true,flat(tx([#num(e)#e.body],z:if e.level==1{14pt}else{12pt},b:true)))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,mid(tx(c,z:10.5pt,b:true)))
  show figure.where(kind:table): set figure.caption(position:top)
  show figure:it=>block(above:18pt,below:18pt,it)
  set math.equation(numbering:"(1)",number-align:right)
  let table-lines=(x,y)=>none
  show table:it=>if it.stroke==table-lines{it}else{context{
    let pos=here().position()
    let h=it.children.find(x=>x.func()==table.header)
    if h==none{table(columns:it.columns,inset:it.inset,align:it.align,stroke:table-lines,
      table.hline(stroke:1pt),..it.children,table.hline(stroke:1pt))}
    else{
      let continuation=context{
        if here().page() > pos.page{
          let f=query(figure.where(kind:table)).filter(x=>{
            let pp=x.location().position()
            pp.page < pos.page or (pp.page==pos.page and pp.y<=pos.y)
          }).at(-1,default:none)
          if f!=none{
            let num=numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))
            block(width:100%,inset:(bottom:6pt),mid(tx([表#num （续）],z:10.5pt,b:true)))
          }
        }
      }
      let nh=table.header(table.cell(colspan:it.columns.len(),inset:0pt,stroke:none,continuation),table.hline(stroke:1pt),
        ..h.children,table.hline(stroke:.5pt),repeat:true)
      table(columns:it.columns,inset:it.inset,align:it.align,stroke:table-lines,
        ..it.children.map(x=>if x==h{nh}else{x}),table.hline(stroke:1pt))
    }
  }}
  s("body")
  if has(s("bibliography")){br();head([参考文献]);render-bib(s("bibliography"),size:12pt,leading:base,entry-spacing:base)}
  if not blind and has(s("acknowledgements")){br();head([致 谢]);s("acknowledgements")}
  let ac=<cczu-app-section>
  let apps=counter("cczu-app")
  let app-toc=<cczu-app-toc>
  let app-head(x)=context{
    let a=numbering("A",apps.get().first())
    [#metadata([附录 #a])<cczu-app-toc>]
    sect([附 录 #a])
    if has(x){sect(x,z:14pt)}
  }
  let app-start()={
    apps.step()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let af(n)={numbering("A",apps.get().first())+str(n)}
  if has(s("appendix")){
    br()
    {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>numbering("A.1",..ns.pos()),supplement:[节])
      set figure(numbering:af)
      set math.equation(numbering:n=>[(#af(n))])
      context{
        if query(ac).len()==0{app-start();app-head([])}
      }
      show heading:e=>{
        if e.level==1{
          br()
          [#metadata(none)<cczu-app-section>]
          app-start()
          app-head(e.body)
        }else{
          block(above:9pt,below:9pt,sticky:true,flat(tx(context [#numbering(e.numbering,..counter(heading).at(e.location())) #e.body],b:true)))
        }
      }
      let ax=if s("appendix").func()==[].func(){s("appendix").children}else{(s("appendix"),)}
      let k=ax.position(x=>x.func()==heading and x.at("depth",default:1)==1)
      if k==none{s("appendix")}else{
        let prefix=ax.slice(0,k)
        if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        ax.at(k)
        prefix.join()
        ax.slice(k+1).join()
      }
    }
  }
  if not blind and has(s("declaration")){br();app-start();app-head([团队成果授权书]);s("declaration")}
  [#metadata(none)<cczu-last>]
}
