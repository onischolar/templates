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
  let units(a)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"") not in ("",none))
  let all-units=authors.map(units).flatten()
  let us=all-units.map(u=>u.name).dedup()
  let bylines(en:false)={
    if authors.len()>0{
      let nn=if en{"name_en"}else{"name"}
      let all=authors.filter(a=>a.at(nn,default:"")!="").map(a=>{
        let ix=units(a).map(u=>str(us.position(x=>x==u.name)+1)).dedup()
        [#a.at(nn)#if us.len()>1 and ix.len()>0{super(ix.join(","))}]
      })
      if all.len()>0{plain(all.join(if en{", "}else{[　]}),font:if en{latin-serif}else{cn},style:if en{"italic"}else{"normal"})}
      for (i,u) in us.enumerate(){
        let txt=if not en{u}else{
          let provided=all-units.find(x=>x.name==u and x.at("name_en",default:"") not in ("",none))
          if provided==none{""}else{provided.name_en}
        }
        if txt not in ("",none){plain([#if us.len()>1{[#(i+1). ]}#txt],font:if en{latin-serif}else{cn},style:if en{"italic"}else{"normal"})}
      }
    }
    note(if en{[Corresponding author: ]}else{[通信作者：]},if en{"correspondence_en"}else{"correspondence"},en:en,private:true)
  }
  let abstract(en:false)={
    let en-labels=("Objective","Methods","Results","Conclusions")
    let cn-labels=("目的","方法","结果","结论")
    let name=("objective","methods","results","conclusions")
    let a=name.zip(if en{en-labels}else{cn-labels}).map(((k,label))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if c!=[]{[#strong(label)#h(.55em)#c]}
    }).filter(x=>x!=none)
    let raw=s(if en{"abstract-en"}else{"abstract"})
    let data=if a.len()>0{if raw not in (none,[],[ ],""){[#raw#parbreak()#a.join([　])]}else{a.join([　])}}else{raw}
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
  plain(meta.title,fs:16pt,pitch:31.2pt,weight:"bold")
  bylines()
  note([DOI: ],"doi",private:true)
  abstract()
  note([临床试验注册：],"registration",private:true)
  if meta.keywords_list.len()>0{plain([#strong[关键词：]#meta.keywords_list.join("；")])}
  note([基金项目：],"funding",private:true)
  if m("title_en")!=""{v(8pt);plain(m("title_en"),fs:16pt,pitch:31.2pt,font:latin-serif,weight:"bold")}
  bylines(en:true)
  abstract(en:true)
  note([Trial registration: ],"registration_en",en:true,private:true)
  if meta.keywords_en_list.len()>0{plain([#strong[【Key words】] #meta.keywords_en_list.join("; ")],font:latin-serif+zh-serif)}
  note([Fund program: ],"funding_en",en:true,private:true)
  if s("abstract")!=[] or s("abstract-en")!=[]{v(10.5pt)}
  let body=slots.body
  set heading(numbering:(..c)=>{
    let d=c.pos()
    if d.len()==1{numbering("一、",d.last())}
    else if d.len()==2{numbering("1.",d.last())}
    else if d.len()==3{numbering("（1）",d.last())}
    else{numbering("①",d.last())}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:10pt,spacing:10pt,justify:false)
  show heading:set block(sticky:true,above:10pt,below:10pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9pt,font:cn)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show regex("[!-~]{48,}"):t=>t.text.clusters().chunks(13).map(c=>c.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:14pt,below:14pt)
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show figure.where(kind:table):f=>context{
    let no=counter(figure.where(kind:table)).at(f.location()).first()
    let rows=m("table_rules").split("\n").map(v=>v.split("｜")).filter(v=>v.len()==2 and v.first()==str(no))
    let selected=rows.map(v=>v.last())
    if selected.len()>0{
      show table:set table(stroke:(_,y)=>{
        if y==0{(top:.9pt,bottom:.5pt)}
        else if str(y) in selected{(top:.45pt)}
      })
      f
    }else{f}
  }
  show table.cell:set text(font:cn,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  note([伦理审批：],"ethics",private:true)
  body
  if s("appendix")!=[]{
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  note([利益冲突　],"conflict",private:true)
  if not blind and s("acknowledgements")!=[]{plain([#strong[志谢　]#s("acknowledgements")])}
  note([作者贡献声明　],"contributions",private:true)
  note([数据可用性声明　],"data_availability",private:true)
  note([协作组成员　],"collaborators",private:true)
  if s("bibliography") not in (none,[],[ ]){
    block(sticky:true,plain([参考文献],fs:12pt,weight:"bold",edge:center))
    set par(justify:false)
    render-bib(s("bibliography"),size:9pt,leading:5.4pt)
  }
}
